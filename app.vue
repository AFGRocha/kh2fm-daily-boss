<template>
    <div v-if="isMobile"> 
        <div class="load">
            <img class="loading-gif" height="200" width="200" src="/assets/heart.gif" />
            <p>Not supported on mobile devices</p>
        </div></div>
    <div v-else>
        <div v-if="downloadLink" class="seed-background">
            <div class="seed-header">
                <a class="title" href="/">{{ title }}</a>
                <div @click="randomSeed" class="sub-action">Finished and want more? Randomize a boss by clicking here!</div>
            </div>
            <div class="info-grid">
                <div class="seeded-boss">
                    <h2 v-if="fight">{{ fight }}</h2>
                    <img v-if="fight" class="boss-image" :src="'/assets/bosses/' + fight + '.webp'" />
                </div>
                <div class="seeded-table">
                    <div class="seeded-tab">Inventory and Stats</div>
                    <div class="seeded-inventory">
                        <div class="game-object-row seeded-weapons">
                            <span class="game-object-type weapon-label">Weapon</span><span class="game-object-name seeded-weapon-name"><img height="29" width="21" src="/assets/icons/keyblade_icon.png"><span v-if="usedKeyblade">{{ usedKeyblade }}</span></span>
                        </div>
                        <div class="game-object-row seeded-weapons" v-for="value in driveWeapons">
                            <span class="game-object-type weapon-label">Weapon</span><span class="game-object-name seeded-weapon-name-drive"><img height="29" width="21" src="/assets/icons/keyblade_icon.png">{{ value }}</span>
                        </div>
                        <div class="game-object-row seeded-armor" v-for="value in usedArmor">
                            <span class="game-object-type armor-label">Armor</span><span class="game-object-name seeded-armor-name"><img height="26" width="27" src="/assets/icons/armor_icon.png">{{ value }}</span>
                        </div>
                        <div class="game-object-row seeded-accessories" v-for="value in usedAcessories">
                            <span class="game-object-type accessory-label">Accessory</span><span class="game-object-name seeded-accessory-name"><img height="26" width="28" src="/assets/icons/accessory_icon.png">{{ value }}</span>
                        </div>
                        <div class="game-object-row seeded-items" v-for="value in usedItems">
                            <span class="game-object-type item-label">Item</span><span class="game-object-name seeded-item-name"><img height="29" width="20" src="/assets/icons/item_icon.png">{{ value }}</span>
                        </div>
                        <div class="game-object-row seeded-stock" v-for="value in usedStock">
                            <span class="game-object-type stock-label">Stock</span><span class="game-object-name seeded-stock-name"><img height="22" width="27" src="/assets/icons/stock_icon.png">{{ value }}</span>
                        </div>
                        <div class="game-object-row seeded-magic" v-for="value in usedSummons">
                            <span class="game-object-type magic-label">Summon</span><span class="game-object-name seeded-magic-name"><img height="24" width="27" :src="'/assets/icons/' + value + '.png'">{{ value }}</span>
                        </div>
                        <div class="game-object-row seeded-drive" v-for="value in usedDrives">
                            <span class="game-object-type drive-label">Drive</span><span class="game-object-name seeded-drive-name"><img height="24" width="27" :src="'/assets/icons/' + value + '.png'">{{ value }}</span>
                        </div>
                        <div class="game-object-row seeded-stats">
                            <span class="game-object-type stats-label">Stats</span><span class="game-object-name seeded-stats-name"><img height="19" width="48" src="/assets/icons/hp_icon.png"><span v-if="hpRewards">{{ hpRewards }}</span></span>
                        </div>
                        <div class="game-object-row seeded-stats">
                            <span class="game-object-type stats-label">Stats</span><span class="game-object-name seeded-stats-name"><img height="19" width="48" src="/assets/icons/mp_icon.png"><span v-if="mpRewards">{{ mpRewards }}</span></span>
                        </div>
                        <div class="game-object-row seeded-stats">
                            <span class="game-object-type stats-label">Stats</span><span class="game-object-name seeded-stats-name"><img height="19" width="48" src="/assets/icons/drive_icon.png"><span v-if="driveRewards">{{ driveRewards }}</span></span>
                        </div>
                        <div class="game-object-row seeded-stats">
                            <span class="game-object-type stats-label">Other</span><span class="game-object-name seeded-stats-name"><img height="19" width="48" src="/assets/icons/arsup_icon.png"><span v-if="armorSlotRewards">{{ armorSlotRewards }}</span></span>
                        </div>
                        <div class="game-object-row seeded-stats">
                            <span class="game-object-type stats-label">Other</span><span class="game-object-name seeded-stats-name"><img height="19" width="48" src="/assets/icons/acsup_icon.png"><span v-if="accessorySlotRewards">{{ accessorySlotRewards }}</span></span>
                        </div>
                        <div class="game-object-row seeded-stats">
                            <span class="game-object-type stats-label">Other</span><span class="game-object-name seeded-stats-name"><img height="19" width="48" src="/assets/icons/itemup_icon.png"><span v-if="itemSlotRewards">{{ itemSlotRewards }}</span></span>
                        </div>
                        <div class="game-object-row seeded-stats">
                            <span class="game-object-type stats-label">Other</span><span class="game-object-name seeded-stats-name"><img height="24" width="48" src="/assets/icons/charm.png">Exp multiplier x{{ expMultiplier }}</span>
                        </div>
                    </div>
                </div>
                <div class="seeded-table">
                    <div class="seeded-tab">Abilities</div>
                    <div class="seeded-inventory">
                        <div class="game-object-row seeded-magic" v-for="value in usedMagic">
                            <span class="game-object-type magic-label">Magic</span><span class="game-object-name seeded-magic-name"><img height="24" width="27" src="/assets/icons/magic_icon.png">{{ value }}</span>
                        </div>
                        <div class="game-object-row" :class="'seeded-' + value.type.toLowerCase() + (value.type === 'Action' ? 's' : '')" v-for="value in usedSoraAbilities">
                            <span class="game-object-type" :class="value.type.toLowerCase() + '-label'">{{ value.type }}</span><span class="game-object-name" :class="'seeded-' + value.type.toLowerCase() + (value.type === 'Action' ? 's' : '') + '-name'"><img height="25" width="25" src="/assets/icons/ability_icon.png">{{ value.name }}</span>
                        </div>
                    </div>
                </div>
                <div class="seeded-table">
                    <div class="seeded-tab">Donald & Goofy</div>
                    <div class="seeded-inventory">
                        <div class="game-object-row" :class="'seeded-' + value.type.toLowerCase() + (value.type === 'Action' ? 's' : '')" v-for="value in usedDonaldAbilities">
                            <span class="game-object-type" :class="value.type.toLowerCase() + '-label'">{{ value.type }}</span><span class="game-object-name" :class="'seeded-' + value.type.toLowerCase() + (value.type === 'Action' ? 's' : '') + '-name'"><img height="25" width="25" src="/assets/icons/ability_icon.png">{{ value.name }}</span>
                        </div>
                        <div class="game-object-row" :class="'seeded-' + value.type.toLowerCase() + (value.type === 'Action' ? 's' : '')" v-for="value in usedGoofyAbilities">
                            <span class="game-object-type" :class="value.type.toLowerCase() + '-label'">{{ value.type }}</span><span class="game-object-name" :class="'seeded-' + value.type.toLowerCase() + (value.type === 'Action' ? 's' : '') + '-name'"><img height="25" width="25" src="/assets/icons/ability_icon.png">{{ value.name }}</span>
                        </div>
                    </div>
                </div>
            </div>  
            <div class="seed-footer">
                <div>
                    <p v-if="seedParam" class="download-button" @click="download">Download Seed</p>
                    <p v-else class="download-button" @click="download">Download Daily Seed</p>
                    <button class="how-to-play-button" type="button" @click="showHowToPlay = true">How To Play</button>
                </div>
                <p class="copyright-disclaimer">&copy; This is a non-profit fan mod. Kingdom Hearts 2 Final Mix is owned by Square Enix and Disney.</p>
            </div>
            <div
                v-if="showHowToPlay"
                class="modal-backdrop"
                @click.self="showHowToPlay = false"
                @keydown.esc.window="showHowToPlay = false"
            >
                <section class="how-to-play-modal" role="dialog" aria-modal="true" aria-labelledby="how-to-play-title">
                    <button class="modal-close-button" type="button" aria-label="Close" @click="showHowToPlay = false">&times;</button>
                    <h2 id="how-to-play-title">How To Play</h2>
                    <p>To play this mod you will need:</p> 
                    <ul>
                        <li>A legal copy of Kingdom Hearts HD 1.5+2.5 ReMIX</li>
                        <li>OpenKH</li>
                        <li>.NET 8.0 Runtime</li>
                    </ul>
                    <div>
                        <p>You can find a guide to install OpenKH here: <a href="https://gamebanana.com/tuts/19603" target="_blank" rel="noopener noreferrer">https://gamebanana.com/tuts/19603</a></p>
                        <p>Once you are done setting up OpenKH for KH2FM you can download the daily seed and add it to your OpenKH Mod Manager and go into Mod Loader to Build and Run it or press F5.</p>
                        <p>Note that everyday you need to replace your mod file with the new generated one.</p>
                        <video width="640" height="360" controls>
                            <source src="/assets/tutorial.mp4" type="video/mp4">
                            Your browser does not support the video tag.
                        </video>
                        <p>All set, you can now start a new game and do your daily!</p>
                    </div>
                </section>
            </div>
        </div>
        <div v-else class="load">
            <img class="loading-gif" height="200" width="200" src="/assets/heart.gif" />
        </div>
    </div>
</template>

<script setup>
import { ref } from 'vue'
import JSZip from 'jszip'

const title = ref('KH2FM Daily Boss')
const showHowToPlay = ref(false)
const siteUrl = 'https://daily-kh2fm.vercel.app'

useSeoMeta({
    title: 'KH2FM Daily Boss',
    description: 'Take on a Kingdom Hearts II Final Mix boss challenge every day with a randomized ability set. Developed by Daiki',
    ogTitle: 'KH2FM Daily Boss',
    ogDescription: 'Take on a Kingdom Hearts II Final Mix boss challenge every day with a randomized ability set. Developed by Daiki',
    ogType: 'website',
    ogUrl: siteUrl,
    ogImage: `${siteUrl}/assets/icon.png`,
    ogImageAlt: 'KH2FM Daily Boss',
    twitterCard: 'summary',
    twitterTitle: 'KH2FM Daily Boss',
    twitterDescription: 'Take on a Kingdom Hearts II Final Mix boss challenge every day with a randomized ability set. Developed by Daiki',
    twitterImage: `${siteUrl}/assets/icon.png`,
})
let fight = ref("")
let usedKeyblade = ref("")
let usedItems = ref([])
let usedStock = ref([])
let usedArmor = ref([])
let usedAcessories = ref([])
let usedMagic = ref([])
let usedDrives = ref([])
let usedSummons = ref([])
let usedSoraAbilities = ref([])
let usedDonaldAbilities = ref([])
let usedGoofyAbilities = ref([])
let hpRewards = ref("")
let mpRewards = ref("")
let driveRewards = ref("")
let driveWeapons = ref([])
let armorSlotRewards = ref("")
let accessorySlotRewards = ref("")
let itemSlotRewards = ref("")
let expMultiplier = ref(0)

let seedParam = ref("")
let today = ref("")
let downloadLink = ref(null)
let isMobile = ref(false)

const bosses = [
    // {
    //     name: "Seifer - story tutorial",
    //     world: "TT",
    //     localSet: 77,
    //     battleLevel: 0x00010, // TT profile level 1
    // },
    // {
    //     name: "Twilight Thorn",
    //     world: "TT",
    //     localSet: 157,
    //     battleLevel: 0x00010, // TT profile level 1
    // },
    // {
    //     name: "Axel I - Sandlot",
    //     world: "TT",
    //     localSet: 87,
    //     battleLevel: 0x00020, // TT profile level 2
    // },
    // {
    //     name: "Axel II - Mansion Basement Hall",
    //     world: "TT",
    //     localSet: 137,
    //     battleLevel: 0x00040, // TT profile level 3
    // },
    {
        name: "Shan-Yu",
        world: "MU",
        localSet: 75,
        battleLevel: "0x00010", // MU profile level 10
        difficulty: "Easy",
    },
    {
        name: "Storm Rider",
        world: "MU",
        localSet: 79,
        battleLevel: "0x00020", // MU profile level 35
        difficulty: "Normal",
    },
    {
        name: "Thresholder and Possessor",
        world: "BB",
        localSet: 72,
        battleLevel: "0x00010", // BB profile level 13
        difficulty: "Easy",
    },
    {
        name: "Shadow Stalker into Dark Thorn",
        world: "BB",
        localSet: 78,
        battleLevel: "0x00010", // BB profile level 13
        difficulty: "Easy",
    },
    {
        name: "Xaldin",
        world: "BB",
        localSet: 82,
        battleLevel: "0x00020", // BB profile level 36
        difficulty: "Normal",
    },
    {
        name: "Cerberus",
        world: "HE",
        localSet: 114,
        battleLevel: "0x00010", // HE profile level 16
        difficulty: "Easy",
    },
    {
        name: "Hydra",
        world: "HE",
        localSet: 171,
        battleLevel: "0x00010", // HE profile level 16
        difficulty: "Easy",
    },
    {
        name: "Hades",
        world: "HE",
        localSet: 201,
        battleLevel: "0x00020", // HE profile level 39
        difficulty: "Normal",
    },
    {
        name: "Pete - Wharf",
        world: "WI",
        localSet: 53,
        battleLevel: "0x00010", // WI profile level 19
        difficulty: "Easy",
    },
    {
        name: "Volcanic Lord and Blizzard Lord",
        world: "AL",
        localSet: 59,
        battleLevel: "0x00010", // AL profile level 22
        difficulty: "Easy",
    },
    {
        name: "Jafar",
        world: "AL",
        localSet: 62,
        battleLevel: "0x00040", // AL profile level 40
        difficulty: "Normal",
    },
    {
        name: "Prison Keeper",
        world: "NM",
        localSet: 52,
        battleLevel: "0x00010", // NM profile level 24
        difficulty: "Easy",
    },
    {
        name: "Oogie Boogie",
        world: "NM",
        localSet: 55,
        battleLevel: "0x00010", // NM profile level 24
        difficulty: "Normal",
    },
    {
        name: "The Experiment",
        world: "NM",
        localSet: 64,
        battleLevel: "0x00040", // NM profile level 41
        difficulty: "Normal",
    },
    {
        name: "Scar",
        world: "LK",
        localSet: 55,
        battleLevel: "0x00010", // LK profile level 26
        difficulty: "Normal",
    },
    {
        name: "Groundshaker",
        world: "LK",
        localSet: 59,
        battleLevel: "0x00040", // LK profile level 43
        difficulty: "Normal",
    },
    {
        name: "Barbossa and Illuminator",
        world: "CA",
        localSet: 60,
        battleLevel: "0x00010", // CA profile level 20
        difficulty: "Normal",
    },
    {
        name: "Grim Reaper II",
        world: "CA",
        localSet: 54,
        battleLevel: "0x00020", // CA profile level 37
        difficulty: "Normal",
    },
    {
        name: "Hostile Program",
        world: "TR",
        localSet: 55,
        battleLevel: "0x00010", // TR profile level 28
        difficulty: "Normal",
    },
    {
        name: "Sark and MCP",
        world: "TR",
        localSet: 58,
        battleLevel: "0x00040", // TR profile level 45
        difficulty: "Normal",
    },
    {
        name: "Demyx",
        world: "HB",
        localSet: 55,
        battleLevel: "0x00080", // HB profile level 30
        difficulty: "Normal",
    },
    {
        name: "Sephiroth",
        world: "HB",
        localSet: 75,
        battleLevel: "0x00004", // HB profile level 80
        difficulty: "Superboss",
    },
    {
        name: "Roxas",
        world: "EH",
        localSet: 65,
        battleLevel: "0x00010", // EH profile level 50
        difficulty: "Hard",
    },
    {
        name: "Xigbar",
        world: "EH",
        localSet: 57,
        battleLevel: "0x00010", // EH profile level 50
        difficulty: "Hard",
    },
    {
        name: "Luxord",
        world: "EH",
        localSet: 58,
        battleLevel: "0x00010", // EH profile level 50
        difficulty: "Hard",
    },
    {
        name: "Saix",
        world: "EH",
        localSet: 56,
        battleLevel: "0x00010", // EH profile level 50
        difficulty: "Hard",
    },
    {
        name: "Xemnas",
        world: "EH",
        localSet: 59,
        battleLevel: "0x00010", // EH profile level 50
        difficulty: "Hard",
    },
    {
        name: "Final Xemnas",
        world: "EH",
        localSet: 75,
        battleLevel: "0x00010", // EH profile level 50
        difficulty: "Hard",
    },
    {
        name: "Vexen - Absent Silhouette",
        world: "HB",
        localSet: 120,
        battleLevel: "0x00002", // HB profile level 50
        difficulty: "Hard",
    },
    {
        name: "Lexaeus - Absent Silhouette",
        world: "HB",
        localSet: 122,
        battleLevel: "0x00010", // HB profile level 8
        difficulty: "Hard",
    },
    {
        name: "Zexion - Absent Silhouette",
        world: "HB",
        localSet: 124,
        battleLevel: "0x00010", // HB profile level 8
        difficulty: "Hard",
    },
    {
        name: "Marluxia - Absent Silhouette",
        world: "HB",
        localSet: 126,
        battleLevel: "0x00004", // HB profile level 80
        difficulty: "Hard",
    },
    {
        name: "Larxene - Absent Silhouette",
        world: "HB",
        localSet: 128,
        battleLevel: "0x00010", // HB profile level 8
        difficulty: "Hard",
    },
    {
        name: "Lingering Will", 
        world: "DC",
        localSet: 68,
        battleLevel: "0x00008", // DC profile level 99
        difficulty: "Superboss",
    },
    {
        name: "Data Xemnas",
        world: "EH",
        localSet: 103,
        battleLevel: "0x00008", // EH profile level 99
        difficulty: "Superboss",
    },
    {
        name: "Data Xigbar",
        world: "EH",
        localSet: 107,
        battleLevel: "0x00008", // EH profile level 99
        difficulty: "Superboss",
    },
    {
        name: "Data Xaldin",
        world: "BB",
        localSet: 98,
        battleLevel: "0x00008", // BB profile level 99
        difficulty: "Superboss",
    },
    {
        name: "Data Vexen",
        world: "HB",
        localSet: 130,
        battleLevel: "0x00008", // HB profile level 99
        difficulty: "Superboss",
    },
    {
        name: "Data Lexaeus",
        world: "HB",
        localSet: 132,
        battleLevel: "0x00008", // HB profile level 99
        difficulty: "Superboss",
    },
    {
        name: "Data Zexion",
        world: "HB",
        localSet: 134,
        battleLevel: "0x00008", // HB profile level 99
        difficulty: "Superboss",
    },
    {
        name: "Data Saix",
        world: "EH",
        localSet: 109,
        battleLevel: "0x00008", // EH profile level 99
        difficulty: "Superboss",
    },
    {
        name: "Data Axel",
        world: "TT",
        localSet: 211,
        battleLevel: "0x00008", // TT profile level 99
        difficulty: "Superboss",
    },
    {
        name: "Data Demyx",
        world: "HB",
        localSet: 140,
        battleLevel: "0x00008", // HB profile level 99
        difficulty: "Superboss",
    },
    {
        name: "Data Luxord",
        world: "EH",
        localSet: 111,
        battleLevel: "0x00008", // EH profile level 99
        difficulty: "Superboss",
    },
    {
        name: "Data Marluxia",
        world: "HB",
        localSet: 136,
        battleLevel: "0x00008", // HB profile level 99
        difficulty: "Superboss",
    },
    {
        name: "Data Larxene",
        world: "HB",
        localSet: 138,
        battleLevel: "0x00008", // HB profile level 99
        difficulty: "Superboss",
    },
    {
        name: "Data Roxas",
        world: "EH",
        localSet: 113,
        battleLevel: "0x00008", // EH profile level 99
        difficulty: "Superboss",
    }
]


onMounted(() => {
  generate();
})


async function generate() {
    isMobile.value = /Mobi|Android/i.test(navigator.userAgent);
    let weekSeeds = []

    if(isMobile.value) {
        return
    }

    const urlParams = new URLSearchParams(window.location.search);
    seedParam.value = urlParams.get("seed");
    let seed = ''
    if (seedParam.value) {
        seed = seedParam.value
        today.value = seedParam.value
    } else {
        const now = new Date()
        const startDate = new Date(now)
        startDate.setUTCDate(now.getUTCDate() - now.getUTCDay())
        for (let i = 0; i < now.getUTCDay(); i++) {
            const date = new Date(startDate)
            date.setUTCDate(startDate.getUTCDate() + i)
            weekSeeds.push(`${String(date.getUTCDate()).padStart(2, '0')}${String(date.getUTCMonth() + 1).padStart(2, '0')}${date.getUTCFullYear()}`)
        }

        seed = `${String(now.getUTCDate()).padStart(2, '0')}${String(now.getUTCMonth() + 1).padStart(2, '0')}${now.getUTCFullYear()}`
        today.value = `${String(now.getUTCDate()).padStart(2, '0')}/${String(now.getUTCMonth() + 1).padStart(2, '0')}/${now.getUTCFullYear()}`
    }

    const possibleBosses = []
    for (const weekSeed of weekSeeds) {
        const weekRandom = createSeed(weekSeed)
        let weekDaily = bosses[Math.floor(weekRandom() * (bosses.length - 1))]
        while (possibleBosses.includes(weekDaily.name)) {
            weekDaily = bosses[Math.floor(weekRandom() * (bosses.length - 1))]
        }
        possibleBosses.push(weekDaily.name)
    }

    const random = createSeed(seed)

    const files = [
        '00battle.bin/Btlv.bin',
        '00battle.bin/Lvup.bin',
        '00progress.bin/tt.bin',
        '00progress.bin/wlds.bin',
        '00progress.bin/zz.bin',
        'ard/tt32/evt.script',
        'ard/tt33/b_14.yml',
        'ard/tt33/btl.script',
        'ard/tt33/evt.script',
        'ard/tt33/map.script',
        '00common.bds.script',
        'mod.yml',
        'dll/DailyBossInfo.dll',
        'SoC ROM.lua',
        "icon.png"
    ]
    let daily = bosses[Math.floor(random() * (bosses.length - 1))]

    while (possibleBosses.includes(daily.name)) {
        daily = bosses[Math.floor(random() * (bosses.length - 1))]
    }

    const keyblades = await fetch ("/indexes/keyblade.json").then(function(response) { return response.json(); })
    const consumables = await fetch ("/indexes/consumables.json").then(function(response) { return response.json(); })
    const armor = await fetch ("/indexes/armor.json").then(function(response) { return response.json(); })
    const acessories = await fetch ("/indexes/acessories.json").then(function(response) { return response.json(); })
    const magic = await fetch ("/indexes/magic.json").then(function(response) { return response.json(); })
    const drives = await fetch ("/indexes/drive.json").then(function(response) { return response.json(); })
    const summons = await fetch ("/indexes/summon.json").then(function(response) { return response.json(); })
    const soraActionAbilities = await fetch ("/indexes/sora.json").then(function(response) { return response.json(); })
    const soraSupportAbilities = await fetch ("/indexes/sora_support.json").then(function(response) { return response.json(); })
    const donaldAbilities = await fetch ("/indexes/donald.json").then(function(response) { return response.json(); })
    const goofyAbilities = await fetch ("/indexes/goofy.json").then(function(response) { return response.json(); })

    fight.value = daily.name

    let btlvSourcePath
    switch (daily.difficulty) {
        case "Easy":
            btlvSourcePath = 'station-btlv/Easy/Btlv.bin'
            break;
        case "Normal":
            btlvSourcePath = 'station-btlv/Normal/Btlv.bin'
            break;
        case "Hard":
            btlvSourcePath = 'station-btlv/Hard/Btlv.bin'
            break;
        case "Superboss":
            btlvSourcePath = 'station-btlv/Superboss/Btlv.bin'
            break;
        default:
            throw new Error(`Unknown boss difficulty: ${daily.difficulty}`)
    }

    const luaFile = '/mod-files/' + encodeURIComponent('SoC ROM.lua')
    const openkhScriptFile = '/mod-files/ard/tt33/' + encodeURIComponent('btl.script')
    const modYmlFile = '/mod-files/' + encodeURIComponent('mod.yml')

    const modYmlResponse = await fetch(modYmlFile)
    let modYmlContent = await modYmlResponse.text()
    modYmlContent = modYmlContent.replace('{{date}}', today.value)
    
    const luaResponse = await fetch(luaFile)
    let luaContent = await luaResponse.text()
    luaContent = luaContent.replace('{{level}}', daily.battleLevel);
    luaContent = luaContent.replace('{{bossName}}', JSON.stringify(daily.name));

    if(seedParam.value) {
        luaContent = luaContent.replace('{{seedParam}}', JSON.stringify(seedParam.value));
    } else {
        luaContent = luaContent.replace('{{seedParam}}', 'nil');
    }
    
    const phaseEndSkips = {
        "Final Xemnas": 3,
        "Data Xemnas": 1,
        "Shadow Stalker into Dark Thorn": 1,
        "Sark and MCP": 1
    }
    luaContent = luaContent.replace('{{phaseEndsToSkip}}', phaseEndSkips[daily.name] || 0);

    expMultiplier.value = Math.floor(random() * 5) + 1
    luaContent = luaContent.replace('{{expMultiplier}}', expMultiplier.value);

    const openkhResponse = await fetch(openkhScriptFile)
    let openkhContent = await openkhResponse.text()
    openkhContent = openkhContent.replace('{{world}}', daily.world);
    openkhContent = openkhContent.replace('{{local}}', daily.localSet);

    // Seed Keyblade (WriteByte)
    const dailyKeyblade = keyblades[Math.floor(random() * (keyblades.length - 1))]
    usedKeyblade.value = dailyKeyblade.name

    luaContent+=`\nWriteByte(Save + ${dailyKeyblade.hex}, 1)`

    //Seed armor slots
    const seededArmorSlotRewards = Math.floor(random() * 3 + 1)
    armorSlotRewards.value = `Armor Slots +${seededArmorSlotRewards}`
    luaContent+=`\nsoraMaxArmorSlots(${seededArmorSlotRewards})`

    //Seed accessory slots 
    const seededAccessorySlotRewards = Math.floor(random() * 3 + 1)
    accessorySlotRewards.value = `Accessory Slots +${seededAccessorySlotRewards}`
    luaContent+=`\nsoraMaxAccesorySlots(${seededAccessorySlotRewards})`

    const seededItemSlotRewards = Math.floor(random() * 4 + 1)
    itemSlotRewards.value = `Item Slots +${seededItemSlotRewards}`
    luaContent+=`\nsoraMaxItemSlots(${seededItemSlotRewards})`

    //Seed Consumable items (WriteByte)
    const itemAmount = Math.floor(random() * 10 + 1)
    const itemController = []
    for (let i = 0; i < itemAmount; i++) {
        const item = consumables[Math.floor(random() * (consumables.length - 1))]
        const amount = Math.floor(random() * 7 + 1)
        if(itemController.includes(item.name)) {
            continue
        }
        itemController.push(item.name)
        if(item.type === "equipable") {
            usedItems.value.push(`${item.name} x${amount}`)
        }
        else {
            usedStock.value.push(`${item.name} x${amount}`)
        }
        luaContent+=`\nWriteByte(Save + ${item.hex}, ${amount})`
    }

    //Seed Armor (WriteByte)
    const armorAmount = Math.floor(random() * seededArmorSlotRewards + 1)
    for (let i = 0; i < armorAmount; i++) {
        const item = armor[Math.floor(random() * (armor.length - 1))]
        if(usedArmor.value.includes(item.name)) {
            continue
        }
        usedArmor.value.push(item.name)
        luaContent+=`\nWriteByte(Save + ${item.hex}, 1)`
    }

    //Seed Acessories (WriteByte)
    const acessoryAmount = Math.floor(random() * seededAccessorySlotRewards)
    for (let i = 0; i < acessoryAmount; i++) {
        const item = acessories[Math.floor(random() * (acessories.length - 1))]
        if(usedAcessories.value.includes(item.name)) {
            continue
        }
        usedAcessories.value.push(item.name)
        luaContent+=`\nWriteByte(Save + ${item.hex}, 1)`
    }

    //Seed Magic (WriteByte)
    //TODO: show proper names 
    const magicAmount = Math.floor(random() * (magic.length + 1))
    const magicController = []
    for (let i = 0; i < magicAmount; i++) {
        const item = magic[Math.floor(random() * (magic.length - 1))]
        const magicTier = Math.floor(random() * 3) + 1;
        if(magicController.includes(item.name)) {
            continue
        }
        magicController.push(item.name)
        usedMagic.value.push(item.name + ' x' + magicTier)
        luaContent+=`\nWriteByte(Save + ${item.hex}, ${magicTier})`
    }

    const summonAmount = Math.floor(random() * (summons.length + 1))
    for (let i = 0; i < summonAmount; i++) {
        const item = summons[Math.floor(random() * (summons.length - 1))]
        if(usedSummons.value.includes(item.name)) {
            continue
        }

        usedSummons.value.push(item.name)
        luaContent+=`\nWriteShort(Save + ${item.hex}, ReadShort(Save + ${item.hex}) | ${item.bitMask})`
    }

    const equippedDriveWeaponForms = new Set()
    const equipDriveWeapon = (form) => {
        if (!form.weaponOffset) {
            throw new Error(`Missing weapon offset for ${form.name}`)
        }
        if (equippedDriveWeaponForms.has(form.name)) {
            return
        }

        const formKeyblade = keyblades[Math.floor(random() * keyblades.length)]
        //luaContent+=`\nWriteByte(Save + ${formKeyblade.hex}, 1)`
        luaContent+=`\nWriteShort(Save + ${form.weaponOffset}, ${formKeyblade.id})`
        driveWeapons.value.push(formKeyblade.name + ` (${form.name} Keyblade)`)
        equippedDriveWeaponForms.add(form.name)
    }

    const driveAmount = Math.floor(random() * (drives.length + 1))
    for (let i = 0; i < driveAmount; i++) {
        const item = drives[Math.floor(random() * drives.length)]
        if(usedDrives.value.includes(item.name)) {
            continue
        }

        usedDrives.value.push(item.name)
        luaContent+=`\nWriteShort(Save + ${item.hex}, ReadShort(Save + ${item.hex}) | ${item.bitMask})`
        if (item.weaponOffset) {
            equipDriveWeapon(item)
        }
    }

    //Seed Sora Abilities (WriteShort)
    const soraActionAbilitiesAmount = Math.floor(random() * 25 + 5)
    let soraHex = 0x2544
    for (let i = 0; i < soraActionAbilitiesAmount; i++) {
        const ability = soraActionAbilities[Math.floor(random() * (soraActionAbilities.length - 1))]
        if (usedSoraAbilities.value.includes(ability)) {
            continue
        }
        usedSoraAbilities.value.push(ability)
        luaContent+=`\nWriteShort(Save + ${soraHex}, ${ability.hex})`
        soraHex += 2
    }

    const soraSupportAbilitiesAmount = Math.floor(random() * 31 + 5)
    for (let i = 0; i < soraSupportAbilitiesAmount; i++) {
        const ability = soraSupportAbilities[Math.floor(random() * (soraSupportAbilities.length - 1))]
        if (usedSoraAbilities.value.includes(ability)) {
            continue
        }
        usedSoraAbilities.value.push(ability)
        luaContent+=`\nWriteShort(Save + ${soraHex}, ${ability.hex})`
        soraHex += 2
    }

    const autoDriveForms = {
        "Auto Valor": "Valor Form",
        "Auto Master": "Master Form",
        "Auto Final": "Final Form"
    }
    for (const ability of usedSoraAbilities.value) {
        const formName = autoDriveForms[ability.name]
        if (formName && !equippedDriveWeaponForms.has(formName)) {
            const form = drives.find((item) => item.name === formName)
            if (!form) {
                throw new Error(`Missing drive entry for ${formName}`)
            }
            equipDriveWeapon(form)
        }
    }

    //Sort Sora Ability UI Array
    usedSoraAbilities.value.sort((a, b) => {
        const typeOrder = { Action: 0, Growth: 1, Support: 2 }
        return typeOrder[a.type] - typeOrder[b.type]
    })


    //Seed Donald Abilities (WriteShort)
    const donaldAbilitiesAmount = Math.floor(random() * 10 + 4)
    let donaldHex = 0x2658
    for (let i = 0; i < donaldAbilitiesAmount; i++) {
        const ability = donaldAbilities[Math.floor(random() * (donaldAbilities.length - 1))]
        if (usedDonaldAbilities.value.includes(ability)) {
            continue
        }
        usedDonaldAbilities.value.push(ability)
        luaContent+=`\nWriteShort(Save + ${donaldHex}, ${ability.hex})`
        donaldHex += 2
    }
    //Sort Donald Ability UI Array
    usedDonaldAbilities.value.sort((a, b) => {
        const typeOrder = { Action: 0, Support: 1 }
        return typeOrder[a.type] - typeOrder[b.type]
    })

    //Seed Goofy Abilities (WriteShort)
    const goofyAbilitiesAmount = Math.floor(random() * 16 + 2)
    let goofyHex = 0x276C
    for (let i = 0; i < goofyAbilitiesAmount; i++) {
        const ability = goofyAbilities[Math.floor(random() * (goofyAbilities.length - 1))]
        if (usedGoofyAbilities.value.includes(ability)) {
            continue
        }
        usedGoofyAbilities.value.push(ability)
        luaContent+=`\nWriteShort(Save + ${goofyHex}, ${ability.hex})`
        goofyHex += 2
    }
    //Sort Goofy Ability UI Array
    usedGoofyAbilities.value.sort((a, b) => {
        const typeOrder = { Action: 0, Support: 1 }
        return typeOrder[a.type] - typeOrder[b.type]
    })


    //Seed max hp
    const seededHpRewards = Math.floor(random() * 20 + 1)
    hpRewards.value = `HP increase x${seededHpRewards}`
    luaContent+=`\nsoraMaxHp(${seededHpRewards})`

    //Seed max mp
    const seededMpRewards = Math.floor(random() * 4 + 1)
    mpRewards.value = `MP increase x${seededMpRewards}`
    luaContent+=`\nsoraMaxMp(${seededMpRewards})`

    //Seed max drive
    const seededDriveRewards = Math.floor(random() * 6 + 1)
    driveRewards.value = `Drive increase x${seededDriveRewards}`
    luaContent+=`\nsoraMaxDrive(${seededDriveRewards})`

    luaContent+=`\nend`

    //Zipping Mod
    const zip = new JSZip()

    for (const path of files) {
    if (path === 'SoC ROM.lua') {
        zip.file(path, luaContent)
        continue
    }

    if (path === 'ard/tt33/btl.script') {
        zip.file(path, openkhContent)
        continue
    }

    if (path === 'mod.yml') {
        zip.file(path, modYmlContent)
        continue
    }

    const sourcePath = path === '00battle.bin/Btlv.bin' ? btlvSourcePath : path
    const response = await fetch(
        '/mod-files/' + sourcePath.split('/').map(encodeURIComponent).join('/')
    )

    if (!response.ok) {
        throw new Error(`Failed to load ${sourcePath}`)
    }

    zip.file(path, await response.arrayBuffer())
    }

    const blob = await zip.generateAsync({
    type: 'blob',
    compression: 'DEFLATE'
    })

   downloadLink.value = URL.createObjectURL(blob) 
  
}

function download() {
    const link = document.createElement('a')
    link.href = downloadLink.value
    const date = today.value.replace(/\//g, '-')
    link.download = `KHF2M_Daily_Boss_${date}.zip`
    link.click()
}

function createSeed(seed) {
    let state = 2166136261
    for (const char of String(seed)) {
        state = Math.imul(state ^ char.charCodeAt(0), 16777619)
    }
    state >>>= 0

    return () => {
        let t = state += 0x6D2B79F5
        t = Math.imul(t ^ (t >>> 15), t | 1)
        t ^= t + Math.imul(t ^ (t >>> 7), t | 61)
        return ((t ^ (t >>> 14)) >>> 0) / 4294967296
    }
}

async function randomSeed() {
    const randomNum = Math.floor(Math.random() * 100000000).toString()
    window.location.assign(`/?seed=${randomNum}`)
}

</script>

<style>
@font-face {
    font-family: 'DFPW5';
    src: url('fonts/DFPW5_EUR.ttf') format('truetype');
    font-weight: normal;
    font-style: normal;
}

@font-face {
    font-family: 'KH2MENU';
    src: url('fonts/KH2_ALL_MENU_I.TTF') format('truetype');
    font-weight: normal;
    font-style: normal;
}

body {
    display: block;
    margin: 0;
    padding: 0;
    background-color: #000012;
}

.seed-background {
    background-color: #1d1d1d;
}

.seed-header {
    background-image: url('/assets/header_background.png');
    background-repeat: no-repeat;
    background-size: cover;
    background-size: 100%;
    height: 162px;
    padding-top: 20px;
    padding-left: 100px;
    display: flex;
    justify-content: space-between; 
}

.seed-footer {
    background-image: url('/assets/footer_background.png');
    background-repeat: no-repeat;
    background-size: cover;
    background-size: 100%;
    height: 182px;
    padding-left: 5%;
    display: flex;
    justify-content: space-between;
    overflow: hidden;
}

.download-button {
    margin-top: 15px;
    color: #fea316;
    cursor: pointer;
    font-family: 'DFPW5', sans-serif;
    font-size: 2.1vw;
    font-style: italic;
    text-shadow: 2px 2px 4px #000000;
}

.how-to-play-button {
    padding: 0;
    border: 0;
    color: #0bcff9;
    background: transparent;
    cursor: pointer;
    font-family: 'DFPW5', sans-serif;
    font-size: 2.1vw;
    font-style: italic;
    text-align: left;
    text-shadow: 2px 2px 4px #000000;
}

.modal-backdrop {
    position: fixed;
    inset: 0;
    z-index: 10;
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 16px;
    background: rgba(0, 0, 0, 0.75);
}

.how-to-play-modal {
    position: relative;
    box-sizing: border-box;
    width: min(100%, 760px);
    max-height: calc(100vh - 32px);
    overflow-y: auto;
    scrollbar-color: auto;
    padding: 48px 30px 30px;
    border-radius: 20px;
    color: #fff;
    background: #1d1d1d;
    box-shadow: 0 8px 32px rgba(0, 0, 0, 0.7);
    font-family: 'DFPW5', sans-serif;
    font-size: 22px;
    line-height: 1.4;
    overflow-wrap: anywhere;
}

.how-to-play-modal h2 {
    margin-top: 0;
    color: #0bcff9;
}

.how-to-play-modal a {
    color: #0395b6;
}

.how-to-play-modal video {
    display: block;
    width: 100%;
    max-width: 640px;
    height: auto;
    margin: 0 auto;
}

.modal-close-button {
    position: absolute;
    top: 12px;
    right: 12px;
    width: 36px;
    height: 36px;
    border: 0;
    border-radius: 50%;
    color: #fff;
    background: transparent;
    cursor: pointer;
    font-family: sans-serif;
    font-size: 28px;
    line-height: 1;
}

.copyright-disclaimer {
    margin-top: 7vw;
    margin-right: 20px;
    color: #35a2e7;
    font-family: 'DFPW5', sans-serif;
    font-size: 1.2vw;
    text-shadow: 2px 2px 4px #000000;
}

.title {
    display: block;
    font-family: 'KH2MENU', sans-serif;
    font-size: 1.6vw;
    color: #fff;
    text-decoration: none;
    background: #000680;
    border-radius: 50px;
    padding: 15px 15px 20px 30px;
    width: 30%;
    height: 2.4vw;
    text-shadow: 2px 2px 4px #000000;
    box-shadow: inset 0.2em 0.2em 0.2em 0 rgba(0, 14, 255, 1), inset -0.2em -0.2em 0.2em 0 rgba(0, 4, 95, 1);
}

.sub-action {
    font-family: 'DFPW5', sans-serif;
    font-size: 1.1vw;
    color: #fff;
    background: #00068075;
    border-radius: 50px;
    padding: 15px 15px 20px 30px;
    width: 38%;
    height: 1.2vw;
    margin-top: 10px;
    margin-right: 30px;
    text-shadow: 2px 2px 4px #000000;
    box-shadow: inset 0.2em 0.2em 0.2em 0 rgba(0, 14, 255, 1), inset -0.2em -0.2em 0.2em 0 rgba(0, 4, 95, 1);
    cursor: pointer;
}

.boss-image {
    max-height: 37vh;
    max-width: 20vw;
    margin: 20px;
}

.seeded-boss {
    width: 25%;
    height: 80%;
    margin: 50px 20px;
    font-size: 0.8vw;
    color: #fff;
    border-radius: 20px;
    background-color: #4e4e4e23;
    box-shadow: inset 0.2em 0.2em 0.2em 0 rgba(255,255,255,0.5), inset -0.2em -0.2em 0.2em 0 rgba(0,0,0,0.5);
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
}

.info-grid {
    display: flex;
    height: 60vh;
    width: 100%;
    font-family: 'DFPW5', sans-serif;
    text-shadow: 2px 2px 4px #000000;
}

.seeded-tab {
    color: #fff;
    margin-top: -60px;
    margin-bottom: 20px;
    height: 35px;
    background: #550601;
    padding-left: 20px;
    padding-top: 5px;
    border-radius: 20px 0px 20px 0px;
    box-shadow: inset 0.2em 0.2em 0.2em 0 rgba(152,85,76,1), inset -0.2em -0.2em 0.2em 0 rgba(0,0,0,0.5);
}

.seeded-table {
    background-color: #1a1a1a;
    font-size: 1.1vw;
    border-radius: 20px;
    background-color: #4e4e4e23;
    box-shadow: inset 0.2em 0.2em 0.2em 0 rgba(255,255,255,0.5), inset -0.2em -0.2em 0.2em 0 rgba(0,0,0,0.5);
    padding: 10px;
    max-height: 95%;
    max-width: 22%; 
    display: flex;
    flex-direction: column;
}

.seeded-inventory {
    flex: 1;
    min-height: 0;
    overflow-y: auto;
    scrollbar-color: auto;
}   

.game-object-row {
    color: #fff;
    border-radius: 50px;
    height: 46px;
    display: flex;
    align-items: center;
}

.game-object-name {
    height: 46px;
    width: 300px;
    border-radius: 50px;
    display: flex;
    align-items: center;
    margin-left: -13px;
}

.game-object-type {
    height: 46px;
    width: 130px;
    border-radius: 50px;
    display: flex;
    align-items: center;
    justify-content: center;
    padding-right: 30px;
    clip-path: polygon(0% 0%, 75% 0%, 90% 50%, 75% 100%, 0% 100%);
}

.seeded-weapons {
    background-color: #280000;
}

.seeded-weapon-name {
    background-color: #3f0400;
    padding-left: 20px;
    gap: 10px;
}

.seeded-weapon-name-drive {
    background-color: #3f0400;
    padding-left: 20px;
    gap: 10px;
    font-size: 0.8vw;
}

.weapon-label {
    color: #fc8b7b;
    background-color: #571109;
}

.seeded-armor {
    background-color: #251b00;
}

.seeded-armor-name {
    background-color: #3b2d00;
    padding-left: 18px;
    gap: 8px;
}

.armor-label {
    color: #ffe853;
    background-color: #695500;
}

.seeded-accessories {
    background-color: #011023;
}

.seeded-accessory-name {
    background-color: #011b3c;
    padding-left: 18px;
    gap: 8px;
}

.accessory-label {
    color: #57bbf7;
    background-color: #002168;
}

.seeded-items {
    background-color: #00180a;
}

.seeded-item-name {
    background-color: #002911;
    padding-left: 22px;
    gap: 10px;
}

.item-label {
    color: #22d320;
    background-color: #005615;
}

.seeded-stock {
    background-color: rgb(48, 22, 0);
}

.seeded-stock-name {
    background-color: #6b3605;
    padding-left: 15px;
    gap: 10px;
}

.stock-label {
    color: #ff910b;
    background-color: #a75c18;
}
.seeded-magic {
    background-color: #2e042b;
}

.seeded-magic-name {
    background-color: #4d0d4a;
    padding-left: 17px;
    gap: 10px;
}

.magic-label {
    color: #be3df5;
    background-color: #7814a3;
}

.seeded-drive {
    background-color: #00191d;
}

.seeded-drive-name {
    background-color: #00292d;
    padding-left: 17px;
    gap: 10px;
}

.drive-label {
    color: #048696;
    background-color: #00292d;
}

.seeded-actions {
    background-color: #011023;
}

.seeded-actions-name {
    background-color: #011b3c;
    padding-left: 20px;
    gap: 8px;
}

.action-label {
    color: #57bbf7;
    background-color: #002168;
}

.seeded-growth {
    background-color: #251b00;
}

.seeded-growth-name {
    background-color: #3b2d00;
    padding-left: 20px;
    gap: 8px;
}

.growth-label {
    color: #ffe853;
    background-color: #695500;
}

.seeded-support {
    background-color: #00180a;
}

.seeded-support-name {
    background-color: #002911;
    padding-left: 20px;
    gap: 10px;
}

.support-label {
    color: #22d320;
    background-color: #005615;
}


.seeded-stats {
    background-color: #011023;
}

.seeded-stats-name {
    background-color: #011b3c;
    padding-left: 10px;
    gap: 8px;
}

.stats-label {
    color: #57bbf7;
    background-color: #002168;
}

.load {
    height: 100vh;
    background-color: #000000;
    display: flex;
    justify-content: center;
    align-items: center;
    flex-direction: column;
    color: #fff;
    font-family: 'DFPW5', sans-serif;
}

/* The scrollbar itself */
::-webkit-scrollbar {
  width: 15px;
  height: 10px;
}

/* The background track */
::-webkit-scrollbar-track {
  background: #171717;
}

/* The draggable thumb */
::-webkit-scrollbar-thumb {
  background: #7b7b7b;
  box-shadow: inset 0.2em 0.2em 0.2em 0 rgba(255,255,255,0.5), inset -0.2em -0.2em 0.2em 0 rgba(0,0,0,0.5);
}

/* Hover effect */
::-webkit-scrollbar-thumb:hover {
  background: #9a9a9a;
}
</style>