<template>
  <h1>{{ message }}</h1>
  <button @click="generate">Generate</button>
  <h2>{{ fight }}</h2>
  <h3>{{ script }}</h3>
</template>

<script setup>
import { ref } from 'vue'
import JSZip from 'jszip'

const message = ref('O Daiki é ganda maluco')
let fight = ref("")
let script = ref("")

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
    },
    {
        name: "Storm Rider",
        world: "MU",
        localSet: 79,
        battleLevel: "0x00020", // MU profile level 35
    },
    {
        name: "Thresholder and Possessor",
        world: "BB",
        localSet: 72,
        battleLevel: "0x00010", // BB profile level 13
    },
    {
        name: "Shadow Stalker",
        world: "BB",
        localSet: 78,
        battleLevel: "0x00010", // BB profile level 13
    },
    {
        name: "Xaldin",
        world: "BB",
        localSet: 82,
        battleLevel: "0x00020", // BB profile level 36
    },
    {
        name: "Cerberus",
        world: "HE",
        localSet: 114,
        battleLevel: "0x00010", // HE profile level 16
    },
    {
        name: "Hydra",
        world: "HE",
        localSet: 171,
        battleLevel: "0x00010", // HE profile level 16
    },
    {
        name: "Hades - final encounter, opening stage",
        world: "HE",
        localSet: 201,
        battleLevel: "0x00020", // HE profile level 39
    },
    {
        name: "Pete - Wharf",
        world: "WI",
        localSet: 53,
        battleLevel: "0x00010", // WI profile level 19
    },
    {
        name: "Volcanic Lord and Blizzard Lord",
        world: "AL",
        localSet: 59,
        battleLevel: "0x00010", // AL profile level 22
    },
    {
        name: "Jafar",
        world: "AL",
        localSet: 62,
        battleLevel: "0x00040", // AL profile level 40
    },
    {
        name: "Prison Keeper",
        world: "NM",
        localSet: 52,
        battleLevel: "0x00010", // NM profile level 24
    },
    {
        name: "Oogie Boogie",
        world: "NM",
        localSet: 55,
        battleLevel: "0x00010", // NM profile level 24
    },
    {
        name: "The Experiment",
        world: "NM",
        localSet: 64,
        battleLevel: "0x00040", // NM profile level 41
    },
    {
        name: "Scar",
        world: "LK",
        localSet: 55,
        battleLevel: "0x00010", // LK profile level 26
    },
    {
        name: "Groundshaker",
        world: "LK",
        localSet: 59,
        battleLevel: "0x00040", // LK profile level 43
    },
    {
        name: "Barbossa and Illuminator",
        world: "CA",
        localSet: 60,
        battleLevel: "0x00010", // CA profile level 20
    },
    {
        name: "Grim Reaper II - Harbor",
        world: "CA",
        localSet: 54,
        battleLevel: "0x00020", // CA profile level 37
    },
    {
        name: "Hostile Program",
        world: "TR",
        localSet: 55,
        battleLevel: "0x00010", // TR profile level 28
    },
    {
        name: "Sark and MCP",
        world: "TR",
        localSet: 58,
        battleLevel: "0x00040", // TR profile level 45
    },
    {
        name: "Demyx",
        world: "HB",
        localSet: 55,
        battleLevel: "0x00080", // HB profile level 30
    },
    {
        name: "Sephiroth",
        world: "HB",
        localSet: 75,
        battleLevel: "0x00004", // HB profile level 80
    },
    {
        name: "Roxas",
        world: "EH",
        localSet: 65,
        battleLevel: "0x00010", // EH profile level 50
    },
    {
        name: "Xigbar",
        world: "EH",
        localSet: 57,
        battleLevel: "0x00010", // EH profile level 50
    },
    {
        name: "Luxord",
        world: "EH",
        localSet: 58,
        battleLevel: "0x00010", // EH profile level 50
    },
    {
        name: "Saix",
        world: "EH",
        localSet: 56,
        battleLevel: "0x00010", // EH profile level 50
    },
    {
        name: "Xemnas",
        world: "EH",
        localSet: 59,
        battleLevel: "0x00010", // EH profile level 50
    },
    {
        name: "Xemnas (The Entire Final Boss)",
        world: "EH",
        localSet: 75,
        battleLevel: "0x00010", // EH profile level 50
    },
    {
        name: "Vexen - Absent Silhouette",
        world: "HB",
        localSet: 120,
        battleLevel: "0x00002", // HB profile level 50
    },
    {
        name: "Lexaeus - Absent Silhouette",
        world: "HB",
        localSet: 122,
        battleLevel: "0x00010", // HB profile level 8
    },
    {
        name: "Zexion - Absent Silhouette",
        world: "HB",
        localSet: 124,
        battleLevel: "0x00010", // HB profile level 8
    },
    {
        name: "Marluxia - Absent Silhouette",
        world: "HB",
        localSet: 126,
        battleLevel: "0x00004", // HB profile level 80
    },
    {
        name: "Larxene - Absent Silhouette",
        world: "HB",
        localSet: 128,
        battleLevel: "0x00010", // HB profile level 8
    },
    {
        name: "Lingering Will",
        world: "DC",
        localSet: 68,
        battleLevel: "0x00008", // DC profile level 99
    },
    {
        name: "Data Xemnas",
        world: "EH",
        localSet: 103,
        battleLevel: "0x00008", // EH profile level 99
    },
    {
        name: "Data Xigbar",
        world: "EH",
        localSet: 107,
        battleLevel: "0x00008", // EH profile level 99
    },
    {
        name: "Data Xaldin",
        world: "BB",
        localSet: 98,
        battleLevel: "0x00008", // BB profile level 99
    },
    {
        name: "Data Vexen",
        world: "HB",
        localSet: 130,
        battleLevel: "0x00008", // HB profile level 99
    },
    {
        name: "Data Lexaeus",
        world: "HB",
        localSet: 132,
        battleLevel: "0x00008", // HB profile level 99
    },
    {
        name: "Data Zexion",
        world: "HB",
        localSet: 134,
        battleLevel: "0x00008", // HB profile level 99
    },
    {
        name: "Data Saix",
        world: "EH",
        localSet: 109,
        battleLevel: "0x00008", // EH profile level 99
    },
    {
        name: "Data Axel",
        world: "TT",
        localSet: 211,
        battleLevel: "0x00008", // TT profile level 99
    },
    {
        name: "Data Demyx",
        world: "HB",
        localSet: 140,
        battleLevel: "0x00008", // HB profile level 99
    },
    {
        name: "Data Luxord",
        world: "EH",
        localSet: 111,
        battleLevel: "0x00008", // EH profile level 99
    },
    {
        name: "Data Marluxia",
        world: "HB",
        localSet: 136,
        battleLevel: "0x00008", // HB profile level 99
    },
    {
        name: "Data Larxene",
        world: "HB",
        localSet: 138,
        battleLevel: "0x00008", // HB profile level 99
    },
    {
        name: "Data Roxas",
        world: "EH",
        localSet: 113,
        battleLevel: "0x00008", // EH profile level 99
    }
]

async function generate() {
  const files = [
    '00battle.bin/BonsList.yml',
    '00battle.bin/Btlv.bin',
    '00battle.bin/EmpList.yml',
    '00battle.bin/PlrpList.yml',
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
    'SoC ROM.lua'
  ]
  const daily = bosses[Math.floor(Math.random() * bosses.length)]
  fight.value = daily.name
  
  const luaFile = '/mod-files/' + encodeURIComponent('SoC ROM.lua')
  const openkhScriptFile = '/mod-files/ard/tt33/' + encodeURIComponent('btl.script')

  const luaResponse = await fetch(luaFile)
  let luaContent = await luaResponse.text()
  luaContent = luaContent.replace('{{level}}', daily.battleLevel);

  const openkhResponse = await fetch(openkhScriptFile)
  let openkhContent = await openkhResponse.text()
  openkhContent = openkhContent.replace('{{world}}', daily.world);
  openkhContent = openkhContent.replace('{{local}}', daily.localSet);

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

    const response = await fetch(
      '/mod-files/' + path.split('/').map(encodeURIComponent).join('/')
    )

    if (!response.ok) {
      throw new Error(`Failed to load ${path}`)
    }

    zip.file(path, await response.arrayBuffer())
  }

  const blob = await zip.generateAsync({
    type: 'blob',
    compression: 'DEFLATE'
  })

  const url = URL.createObjectURL(blob)
  const link = document.createElement('a')
  link.href = url
  link.download = 'openkh-stuff.zip'
  link.click()
  
}
</script>

<style>
button, a {
  display: block;
  margin-bottom: 1em;
}
</style>