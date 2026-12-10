#define WIN32_LEAN_AND_MEAN
#include <Windows.h>
#include <cstdint>
#include <cstring>

namespace
{
using InformationWindow = void (*)(const char*);

std::uintptr_t g_moduleBase = 0;
std::size_t g_imageSize = 0;
std::uintptr_t g_isInMap = 0;
std::uintptr_t g_commandDraw = 0;
std::uintptr_t g_isMenu = 0;
std::uintptr_t g_eventInfo = 0;
std::uintptr_t g_playerGauge = 0;
std::uintptr_t g_fadeStatus = 0;
InformationWindow g_openInformationWindow = nullptr;
bool g_ready = false;

std::size_t StringLength(const char* text)
{
    std::size_t length = 0;
    while (text[length] != '\0')
        ++length;
    return length;
}

void CopyBytes(void* destination, const void* source, std::size_t length)
{
    auto* output = static_cast<unsigned char*>(destination);
    const auto* input = static_cast<const unsigned char*>(source);
    for (std::size_t index = 0; index < length; ++index)
        output[index] = input[index];
}

bool IsReadableProtection(DWORD protection)
{
    switch (protection & 0xFF)
    {
    case PAGE_READONLY:
    case PAGE_READWRITE:
    case PAGE_WRITECOPY:
    case PAGE_EXECUTE_READ:
    case PAGE_EXECUTE_READWRITE:
    case PAGE_EXECUTE_WRITECOPY:
        return true;
    default:
        return false;
    }
}

std::uintptr_t FindSignature(const unsigned char* pattern, const char* mask)
{
    const auto length = StringLength(mask);
    if (g_moduleBase == 0 || length == 0 || length > g_imageSize)
        return 0;

    const auto imageEnd = g_moduleBase + g_imageSize;
    for (auto regionStart = g_moduleBase; regionStart < imageEnd;)
    {
        MEMORY_BASIC_INFORMATION information = {};
        if (VirtualQuery(reinterpret_cast<const void*>(regionStart), &information, sizeof(information)) != sizeof(information))
            return 0;

        const auto regionBase = reinterpret_cast<std::uintptr_t>(information.BaseAddress);
        const auto regionEnd = regionBase + information.RegionSize;
        if (regionEnd <= regionStart)
            return 0;

        const auto scanEnd = regionEnd < imageEnd ? regionEnd : imageEnd;
        if (information.State == MEM_COMMIT &&
            (information.Protect & PAGE_GUARD) == 0 &&
            IsReadableProtection(information.Protect) &&
            scanEnd - regionStart >= length)
        {
            const auto* image = reinterpret_cast<const unsigned char*>(regionStart);
            for (std::size_t offset = 0; offset <= scanEnd - regionStart - length; ++offset)
            {
                std::size_t index = 0;
                for (; index < length; ++index)
                {
                    if (mask[index] != '?' && pattern[index] != image[offset + index])
                        break;
                }

                if (index == length)
                    return regionStart + offset;
            }
        }

        regionStart = scanEnd;
    }

    return 0;
}

std::uintptr_t ResolveRelative(const unsigned char* pattern, const char* mask, std::size_t displacementOffset)
{
    const auto match = FindSignature(pattern, mask);
    if (match == 0 || displacementOffset + sizeof(std::int32_t) > g_imageSize)
        return 0;

    std::int32_t displacement = 0;
    CopyBytes(&displacement, reinterpret_cast<const void*>(match + displacementOffset), sizeof(displacement));
    return match + displacementOffset + sizeof(displacement) + displacement;
}

template <typename T>
bool ReadMemory(std::uintptr_t address, T& value)
{
    if (address == 0)
        return false;

    MEMORY_BASIC_INFORMATION information = {};
    if (VirtualQuery(reinterpret_cast<const void*>(address), &information, sizeof(information)) != sizeof(information) ||
        information.State != MEM_COMMIT ||
        (information.Protect & PAGE_GUARD) != 0 ||
        !IsReadableProtection(information.Protect))
        return false;

    const auto regionStart = reinterpret_cast<std::uintptr_t>(information.BaseAddress);
    const auto regionEnd = regionStart + information.RegionSize;
    if (address > regionEnd || sizeof(value) > regionEnd - address)
        return false;

    CopyBytes(&value, reinterpret_cast<const void*>(address), sizeof(value));
    return true;
}

bool ClearRequest(std::uintptr_t address)
{
    DWORD previousProtection = 0;
    auto* request = reinterpret_cast<void*>(address);
    if (!VirtualProtect(request, sizeof(std::uint8_t), PAGE_EXECUTE_READWRITE, &previousProtection))
        return false;

    *reinterpret_cast<volatile std::uint8_t*>(request) = 0;

    DWORD ignoredProtection = 0;
    if (!VirtualProtect(request, sizeof(std::uint8_t), previousProtection, &ignoredProtection))
        OutputDebugStringA("DailyBossInfo: failed to restore request-byte page protection.\n");
    return true;
}

template <typename T>
T FindFunction(const unsigned char* pattern, const char* mask)
{
    return reinterpret_cast<T>(FindSignature(pattern, mask));
}
}

extern "C" BOOL WINAPI DllMain(HINSTANCE, DWORD, LPVOID)
{
    return TRUE;
}

extern "C" __declspec(dllexport) void OnInit(wchar_t*)
{
    const auto module = GetModuleHandleW(nullptr);
    if (module == nullptr)
        return;

    g_moduleBase = reinterpret_cast<std::uintptr_t>(module);
    const auto* dosHeader = reinterpret_cast<const IMAGE_DOS_HEADER*>(module);
    if (dosHeader->e_magic != IMAGE_DOS_SIGNATURE)
        return;

    const auto* ntHeaders = reinterpret_cast<const IMAGE_NT_HEADERS64*>(g_moduleBase + dosHeader->e_lfanew);
    if (ntHeaders->Signature != IMAGE_NT_SIGNATURE || ntHeaders->OptionalHeader.Magic != IMAGE_NT_OPTIONAL_HDR64_MAGIC)
        return;

    g_imageSize = ntHeaders->OptionalHeader.SizeOfImage;

    static const unsigned char inMapPattern[] =
        "\x48\x83\xEC\x28\xC6\x05\x00\x00\x00\x00\x00\xE8\x00\x00\x00\x00"
        "\x48\x8B\x0D\x00\x00\x00\x00\xBA\x01\x00\x00\x00\x44\x8B\xC2"
        "\xE8\x00\x00\x00\x00\xE8\x00\x00\x00\x00\xE8\x00\x00\x00\x00"
        "\xE8\x00\x00\x00\x00";
    static const char inMapMask[] = "xxxxxx????xx????xxx????xxxxxxxxx????x????x????x????";

    static const unsigned char commandDrawPattern[] =
        "\x40\x56\x48\x83\xEC\x50\x48\x8B\x05\x00\x00\x00\x00\x48\x8B\xF1"
        "\x48\x85\xC0\x74\x0D\x48\x89\x88\x98\x03\x00\x00\x48\x83\xC4\x50"
        "\x5E\xC3\x48\x89\x5C\x24\x60\x48\x89\x6C\x24\x68\x48\x89\x7C\x24"
        "\x70\x4C\x89\x74\x24\x48\x4C\x89\x7C\x24\x40\xE8";
    static const char commandDrawMask[] = "xxxxxxxxx????xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx";

    static const unsigned char menuPattern[] =
        "\x40\x53\x48\x83\xEC\x20\x8B\x15\x00\x00\x00\x00\x48\x8B\xD9"
        "\x48\xC7\x05\x00\x00\x00\x00\x00\x00\x00\x00\x8D\x42\xFF\xA9"
        "\xFA\xFF\xFF\xFF\x75\x12\x83\xFA\x02\x74\x0D\x83\x3D\x00\x00"
        "\x00\x00\x02";
    static const char menuMask[] = "xxxxxxxx????xxxxxx????xxxxxxxxxxxxxxxxxxxxx????x";

    static const unsigned char eventInfoPattern[] =
        "\x40\x57\x48\x83\xEC\x20\x48\x8B\xF9\x48\x8B\x0D\x00\x00\x00\x00"
        "\x48\x85\xC9\x0F\x84\xAF\x00\x00\x00\xE8\x00\x00\x00\x00\x84\xC0"
        "\x0F\x85\xAF\x00\x00\x00\x48\x89\x5C\x24\x30\x48\x8B\x1D\x00\x00"
        "\x00\x00\x48\x89\x74\x24\x38";
    static const char eventInfoMask[] = "xxxxxxxxxxxx????xxxxxxxxxx????xxxxx???xxxxxxxx????xxxxx";

    static const unsigned char playerGaugePattern[] =
        "\x40\x53\x48\x83\xEC\x20\x48\x8B\x0D\x00\x00\x00\x00\x33\xDB"
        "\x48\x85\xC9\x74\x10\x48\x8B\x01\x8D\x53\x01\xFF\x50\x18\x48"
        "\x89\x1D\x00\x00\x00\x00\x48\x8B\x0D\x00\x00\x00\x00\x48\x85"
        "\xC9\x74\x12\x48\x8B\x01\xBA\x01\x00\x00\x00\xFF\x50\x18\x48"
        "\x89\x1D\x00\x00\x00\x00\x48\x8B\x0D\x00\x00\x00\x00\x48\x85"
        "\xC9\x74\x12\x48\x8B\x01\xBA\x01\x00\x00\x00\xFF\x50\x18\x48"
        "\x89\x1D\x00\x00\x00\x00\x48\x8B\x0D\x00\x00\x00\x00\x48\x85"
        "\xC9\x74\x12\x48\x8B\x01\xBA\x01\x00\x00\x00\xFF\x50\x18\x48"
        "\x89\x1D\x00\x00\x00\x00\x48\x8B\x0D\x00\x00\x00\x00";
    static const char playerGaugeMask[] =
        "xxxxxxxxx????xxxxxxxxxxxxxxxxxxx????xxx????xxxxxxxxxxxxxxxxxxx????"
        "xxx????xxxxxxxxxxxxxxxxxxx????xxx????xxxxxxxxxxxxxxxxxxx????xxx????";

    static const unsigned char fadeStatusPattern[] =
        "\x48\x83\xEC\x28\x80\x3D\x00\x00\x00\x00\x00\x75\x5A\x48\x89\x5C"
        "\x24\x20\xE8\x00\x00\x00\x00\xE8\x00\x00\x00\x00\xF3\x48\x0F\x2C"
        "\xD8\x41\xB8\xFF\xFF\xFF\xFF\x48\x8D\x0D\x00\x00\x00\x00\x0F\xB7"
        "\xD3\x66\xF7\xD2\xE8\x00\x00\x00\x00\xB8\x01\x01\x00\x00\x48\x8D"
        "\x0D\x00\x00\x00\x00\x66\x03\xD8\x41\xB8\xA2\x01\x00\x00\x8D\x14"
        "\x1B\xE8\x00\x00\x00\x00\x48\x8D\x0D\x00\x00\x00\x00\xE8\x00\x00"
        "\x00\x00\x48\x8B\x5C\x24\x20\x48\x83\xC4\x28\xE9\x00\x00\x00\x00"
        "\x40\x53\x48\x83\xEC\x20\xE8\x00\x00\x00\x00\xE8\x00\x00\x00\x00"
        "\xF3\x48\x0F\x2C\xD8";
    static const char fadeStatusMask[] =
        "xxxxxx????xxxxxxxxx????x????xxxxxxxxxxxxxx????xxxxxxx????xxxxxxxx"
        "????xxxxxxxxxxxxx????xxx????x????xxxxxxxxxx????xxxxxxx????x????xxxxx";

    static const unsigned char informationWindowPattern[] =
        "\x40\x53\x48\x83\xEC\x20\x48\x8B\xD9\x48\x8B\x0D\x00\x00\x00\x00"
        "\xE8\x00\x00\x00\x00\x48\x8B\x0D\x00\x00\x00\x00\x48\x8B\xD3";
    static const char informationWindowMask[] = "xxxxxxxxxxxx????x????xxx????xxx";

    const auto isInMapAddress = ResolveRelative(inMapPattern, inMapMask, 0x06);
    const auto isMenuAddress = ResolveRelative(menuPattern, menuMask, 0x08);
    g_isInMap = isInMapAddress != 0 ? isInMapAddress + 0x01 : 0;
    g_commandDraw = ResolveRelative(commandDrawPattern, commandDrawMask, 0x09);
    g_isMenu = isMenuAddress >= 0x04 ? isMenuAddress - 0x04 : 0;
    g_eventInfo = ResolveRelative(eventInfoPattern, eventInfoMask, 0x0C);
    g_playerGauge = ResolveRelative(playerGaugePattern, playerGaugeMask, 0x63);
    g_fadeStatus = ResolveRelative(fadeStatusPattern, fadeStatusMask, 0x2A);
    g_openInformationWindow = FindFunction<InformationWindow>(informationWindowPattern, informationWindowMask);

    g_ready = g_isInMap != 0 &&
        g_commandDraw != 0 &&
        g_isMenu != 0 &&
        g_eventInfo != 0 &&
        g_playerGauge != 0 &&
        g_fadeStatus != 0 &&
        g_openInformationWindow != nullptr;

    if (!g_ready)
        OutputDebugStringA("DailyBossInfo: failed to resolve KH2 information-bar symbols.\n");
}

extern "C" __declspec(dllexport) void OnFrame()
{
    if (!g_ready)
        return;

    const auto requestAddress = g_moduleBase + 0x800000;
    std::uint8_t request = 0;
    if (!ReadMemory(requestAddress, request) || request != 1)
        return;

    bool isInMap = false;
    std::uintptr_t commandDraw = 0;
    bool isMenu = false;
    std::uintptr_t eventInfo = 0;
    std::uintptr_t gaugeRoot = 0;
    std::uintptr_t gauge = 0;
    std::uint8_t fade = 0xFF;

    if (!ReadMemory(g_isInMap, isInMap) || !isInMap ||
        !ReadMemory(g_commandDraw, commandDraw) || commandDraw == 0 ||
        !ReadMemory(g_isMenu, isMenu) || isMenu ||
        !ReadMemory(g_eventInfo, eventInfo) || eventInfo != 0 ||
        !ReadMemory(g_playerGauge, gaugeRoot) || gaugeRoot == 0 ||
        !ReadMemory(gaugeRoot + 0x88, gauge) || gauge == 0 ||
        !ReadMemory(g_fadeStatus + 0x108, fade) || fade != 0)
        return;

    if (!ClearRequest(requestAddress))
    {
        OutputDebugStringA("DailyBossInfo: failed to clear the information-bar request.\n");
        return;
    }

    const auto* message = reinterpret_cast<const char*>(g_moduleBase + 0x800004);
    g_openInformationWindow(message);
}
