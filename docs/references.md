# Yago’s Elegy · color study

## Primary reference · GTA Base

[Annis Yago’s Elegy](https://www.gtabase.com/gta-6/vehicles/yagos-elegy) · [original 832×468 image](https://www.gtabase.com/images/gta-6/vehicles/standouts/yagos-elegy.jpg). Use the car with the **CSI door block**, pink illustrated sides, gray seats, cyan headlamp lenses, lime bumper markings, black wheels and pearl roof. The white studio backdrop is not part of the palette. The game image is linked, not bundled.

These are integer means of 3×3 sRGB pixels in that JPEG, centered on zero-based `(x,y)` from the top left, rounded down. They describe a lit image rather than factory paint codes.

| Detail | Sample | Detail | Sample |
| --- | --- | --- | --- |
| Lower intake | `#1b1a20` (555,296) | Shadow under splitter | `#181733` (432,349) |
| Front wheel | `#312f3a` (350,286) | Side glass | `#454755` (268,176) |
| Bucket seat | `#6e7586` (417,173) | Wing | `#c1c0c5` (228,140) |
| Pearl roof | `#eae6eb` (350,138) | Hood pink | `#f1afba` (535,219) |
| Door magenta | `#d80ae0` (290,265) | Violet below CSI | `#5627d9` (305,256) |
| Lamp lens | `#52adc3` (407,260) | Fender accent | `#2db7bc` (376,228) |
| Bumper green | `#14db10` (630,280) | Hood green | `#cae598` (515,230) |
| Illustration | `#d8a2a5` (221,222) | Red decal | `#d2343c` (219,256) |
| Mirror stripe | `#c16ef8` (292,209) | Lower valance | `#583881` (409,313) |

To reproduce the parameter colors in [Night](palette.md#code) and [Day](day.md#code), use the percentages in each palette to average the sRGB channels above. Round each channel to the nearest integer after mixing.

## Supporting views

The garage and road frames distinguish the lights when powered from the tint of the lenses in the primary shot. [GrandTheft.gg](https://grandtheft.gg/vehicles/annis-yagos-elegy/) also describes the white and pink wrap. The following samples use the same method at larger patch sizes. Coordinates are `(x,y)` from top left at the listed viewing width. Scale both coordinates by original width / viewing width and round down. Average each sRGB channel in the indicated square of original pixels centered there, rounding down. Compression, grading and in-game lighting all affect these readings.

| View | What to look for | Samples |
| --- | --- | --- |
| **A** · [GTA6 Motors](https://gta6motors.com/vehicles/yagos-elegy/) · [Progress menu](https://gta6motors.com/img/vehicles/yagos-elegy-gta6.webp) · 2000 wide, 13×13 | Reflective pearl roof, pink-violet vinyl, silver wing, charcoal wheels. The hood and lamp lenses look much cooler here than in the garage. | Roof `#f6f3f5` (950,325), hood `#efc2d2` (1260,525), door `#bd45be` (699,660), lilac `#b57ed8` (756,600), green `#bcdda1` (1195,562), lens `#52788d` (1060,615), wing `#969396` (540,322), wheel `#2d283a` (860,720), through glass `#575f6c` (950,420) |
| **B** · [GTA6 Motors video](https://www.youtube.com/watch?v=xDs1VLZuoKY) · [Cover frame](https://i.ytimg.com/vi/xDs1VLZuoKY/maxresdefault.jpg) · 1280 wide, 7×7 | Side view: curled magenta tentacles, peach illustration, sponsor blocks, dark spokes, seat visible through the window. Treat this edited thumbnail as secondary evidence. | Tentacle `#aa3b7e` (369,465), illustration `#c27f7a` (235,436), seat in shadow `#41363d` (420,330), front red detail `#e62141` (1140,523) |
| **C** · [GTA BOOM, Brother to Brother](https://www.gtaboom.com/gta-6-brother-to-brother-walkthrough-e395) · [Garage](https://media.gtaboom.com/variants/1920/media/images/b8/55/brother-register-6eadfd65152d0e02.jpg) · 900 wide, 9×9 | The nameplate identifies this build. Yellow lamps, cyan grille strip, lime slashes across the pink bumper and blue light on the floor. | Lamp `#fbfda7` (471,335), grille `#8bc3d5` (357,333), bumper `#7de06b` (466,363), underglow `#0d24a4` (401,437) |
| **D** · [GTA BOOM, Bumper to Bumper](https://www.gtaboom.com/gta-6-bumper-to-bumper-walkthrough-16fc) · [Night drive](https://media.gtaboom.com/variants/1920/media/images/57/bd/live-bumper-return-cue-e76b99cc142c7b27.jpg) · 900 wide, 7×7 | Four pink-red rings, violet light below the wing, concentrated blue under the chassis. Warm light ahead, palm silhouettes and a cool horizon. | Inner lamp `#930c59` (482,344), outer lamp `#f5d2f1` (369,343), wing reflection `#341f66` (439,305), glow `#8686f9` (438,405) → `#3242e8` (439,422), road `#0e111a` (620,312), sky `#111520` (475,55) → `#292d38` (461,132) |

[Another rear view](https://media.gtaboom.com/variants/1920/media/images/c3/0a/bumper-escape-fed3ca6516ed323e.jpg) confirms the rings and underglow. [The meet at dusk](https://media.gtaboom.com/variants/1920/media/images/ea/92/bumper-race-5f8289b1f9e79460.jpg) adds a warmer pavement shadow, `#160f16` (476,420 at 900 wide, 9×9). The exact upholstery and underlying paint finish aren’t established by these views.

## Same wrap in different light

Match the CSI block on the door, the tentacles across the front arch, the character by the rear wheel and the lime strokes on the bumper. The opposite side reverses the layout. The bright turquoise light under the **other** car at the meet is not the Elegy’s underglow. Locations below are native pixels, 5×5 means as above.

| View | Cross-check | What changed in the theme |
| --- | --- | --- |
| **E** · [GTA Boss, dusk](https://img.gtaboss.gg/articles/gta-6-yagos-elegy-hero.webp) | CSI block, wing, rear lamps `#e564ce` (430,495). Orange through the spokes `#f79b56` (800,636). Underglow `#3a5ae9` (295,831) to `#c6c7fb` (1270,790). | Warm the numbers; take changed-line signs closer to the blue outer spill than the pale center. |
| **F** · [GTA Boss, meet](https://img.gtaboss.gg/articles/gta-6-yagos-elegy-front-meetup.webp) | Left car: violet `#2b1171` (731,455) and blue `#066694` (754,446) just above CSI. Green `#037c15` (221,610) persists even in shadow. | Keep violet types and cool green strings separate from cyan calls. |
| **G** · [GTA Boss, Stockyard](https://img.gtaboss.gg/articles/gta-6-yagos-elegy-pay-n-spray-register.webp) | Named car with hood intact. Grille `#d1f1fb` (730,647), lamp `#f3e480` (993,650), hood green `#0db22a` (734,549). | Push warnings toward yellow, away from numeric orange. Keep the cyan from the grille. |
| **H** · [Daylight cover](https://i.ytimg.com/vi/2CD1mtamwD8/maxresdefault.jpg) · [video](https://www.youtube.com/watch?v=2CD1mtamwD8) | Same CSI blocks on hood and side. Hood green `#51d24d` (508,372), peach `#f7b39e` (686,325). Edited thumbnail, used only for comparison. | Soften the green without making it yellow. Average the peach and E’s orange for numbers. |

E–G are from [GTA Boss’s Yago guide](https://www.gtaboss.gg/gta-6/guides/gta-6-yagos-elegy). [Night](palette.md) adapts the wheel and intake shadows for the background. [Day](day.md) uses the luminous roof in A instead, with the wheel as ink. Switch between them in the [Rust preview](preview.html).
