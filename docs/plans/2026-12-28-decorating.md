# Decorating Floppy's room: the pieces, what they cost and how to paint them (C1b)

Status: agreed by the owner on 2026-12-28, with the brief in [CURRENT_SLICE.md](../CURRENT_SLICE.md). It belongs to [Floppy's Cottage](2026-12-26-floppy-cottage.md). The room and its first seven paintings are in [the C1a plan](2026-12-28-floppy-room.md).

![Decorating, at its real size on the iPad](2026-12-28-decorating.jpg)

A sketch with the paintings there are so far. Grey cards stand for pieces still to paint.

## How she gets them

- **Everything is on show from the first day,** with its price in Bricks. She pays when she puts a piece in the room for the first time, and then it is hers for good. Putting it away and taking it out again is free.
- **Seven things are hers at once:** the bed, the chest, the round-top window, the cream wall and the plank floor that are there already, and two welcome gifts in the tray, the Braided Rug and the Moss Pot.
- **She can have more of one piece,** such as four chairs. Each is paid for. A wallpaper or a floor is paid for once.
- **Prices are small on purpose.** A simple order pays 20 to 45 Bricks, so each one buys at least one piece. One of everything costs 300.
- **Families' sets, keepsakes and trophies** come later (C3). These first pieces come from friends who are at the Academy already.

## The pieces

Size is in squares of 64 px: wide and deep for what stands or lies, wide and high for what hangs. "Picture" is the size on the screen.

| `id` | Name | Size | Picture | Bricks | Line |
| --- | --- | --- | --- | --- | --- |
| **Stands on the floor** | | | | | |
| `cozy_armchair` | Cozy Armchair | 2 x 1 | 124 x 140 | 15 | Big Cakey tested it. Then he tested it again. |
| `wooden_chair` | Wooden Chair | 1 x 1 | 62 x 110 | 5 | Four good legs. Little Cakey counted them. |
| `tea_table` | Tea Table | 2 x 1 | 126 x 90 | 10 | Mushy says every table needs a muffin. |
| `nightstand` | Nightstand | 1 x 1 | 62 x 84 | 5 | A good place for a book and a glass of water. |
| `writing_desk` | Writing Desk | 2 x 1 | 126 x 110 | 15 | For letters, drawings and very good ideas. |
| `bookshelf` | Bookshelf | 2 x 1 | 124 x 190 | 15 | Sydney put the books in order. Twice. |
| `book_pile` | Pile of Books | 1 x 1 | 60 x 70 | 5 | Sydney says these are the short ones. |
| `star_lamp` | Star Lamp | 1 x 1 | 60 x 170 | 10 | It has a warm, sleepy glow. |
| `tall_mirror` | Tall Mirror | 1 x 1 | 64 x 170 | 10 | Hello, Floppy! |
| `little_stove` | Little Stove | 2 x 1 | 116 x 180 | 15 | Mushy checked it. Perfect for cocoa. |
| `fern_pot` | Potted Fern | 1 x 1 | 64 x 110 | 5 | It likes the quiet corner best. |
| `moss_pot` | Moss Pot | 1 x 1 | 60 x 70 | Gift | A little Glow Moss, all for you. |
| `toy_box` | Toy Box | 2 x 1 | 120 x 84 | 10 | The lid is never quite shut. |
| `blanket_basket` | Blanket Basket | 1 x 1 | 64 x 70 | 5 | Gregory folded these. Very neatly. |
| `floor_cushion` | Floor Cushion | 1 x 1 | 64 x 44 | 5 | Soft enough for a long story. |
| **Lies on the floor** | | | | | |
| `braided_rug` | Braided Rug | 3 x 2 | 190 x 120 | Gift | A present from Mushy. He says it feels like moss. |
| `star_rug` | Star Rug | 2 x 2 | 126 x 116 | 10 | Five points, and all of them are soft. |
| `long_runner` | Long Runner | 4 x 1 | 254 x 58 | 10 | Just right for a hop, skip and jump. |
| **Hangs on the wall** | | | | | |
| `leaf_garland` | Leaf Garland | 4 x 1 | 254 x 62 | 10 | A garland for Garland Academy! |
| `teacup_shelf` | Teacup Shelf | 2 x 1 | 124 x 62 | 10 | One cup for every friend. |
| `forest_picture` | Forest Picture | 2 x 2 | 124 x 100 | 10 | Headmistress Olivia painted it herself. |
| `wall_clock` | Wall Clock | 1 x 1 | 58 x 62 | 5 | Tick, tock. There is plenty of time. |
| `window_wide` | Wide Window | 3 x 2 | 186 x 126 | 10 | Lots of light for a cozy morning. |
| `window_circle` | Round Window | 2 x 2 | 122 x 122 | 10 | Round, like the moon. |

`window_round_top` (Round-Top Window, 2 x 2) becomes a hanging piece too. Line: "You can see the garden from here."

| Wallpaper | Name | Bricks | | Floor | Name | Bricks |
| --- | --- | --- | --- | --- | --- | --- |
| `cream_plaster` | Cream Plaster | Hers | | `warm_plank` | Warm Planks | Hers |
| `blue_stripes` | Blue Stripes | 10 | | `pale_plank` | Pale Planks | 15 |
| `rose_blossom` | Rose Blossom | 10 | | `honey_tiles` | Honey Tiles | 15 |
| `green_ferns` | Green Ferns | 10 | | `soft_check` | Soft Check | 15 |
| `lilac_dots` | Lilac Dots | 10 | | | | |
| `evening_stars` | Evening Stars | 10 | | | | |

The makers, gifts and lines are new for the game, not from the books.

## What to paint

32 pictures in seven requests, with the skill `gemini-pictures`, or by the owner. Cut-outs go in `art/home/` with the `id` as the name, `_` written as `-`, and `wall-` or `floor-` in front of a wallpaper or a floor.

| Request | On one sheet |
| --- | --- |
| 1 | Cozy Armchair, Wooden Chair, Tea Table, Nightstand |
| 2 | Writing Desk, Bookshelf, Pile of Books, Star Lamp |
| 3 | Tall Mirror, Little Stove, Potted Fern, Moss Pot |
| 4 | Toy Box, Blanket Basket, Floor Cushion, Leaf Garland |
| 5 | Teacup Shelf, Forest Picture, Wall Clock, Wide Window, Round Window |
| 6 | Braided Rug, Star Rug, Long Runner: seen from the front and a little from above, like the doormat |
| 7 | The five wallpapers and three floors, one picture each: 896 x 270 and 896 x 384 on the screen, painted at least twice as large |

**In every request:** soft watercolour with fine brown ink lines and warm light, seen square on, like a dollhouse with its front wall open. Carved wood with small round knobs, like the bed. No people, words, shadows on the ground or sparkles. Flat magenta background, with space between the things.

**For single things:**

- **Tall Mirror:** pale, cloudy glass with no one in it. **Forest Picture:** trees and a path, no characters.
- **Moss Pot:** Glow Moss as in `art/academy/items/moss.webp`, pale blue. **Star Lamp:** a paper star on a wooden stand, softly lit.
- **Wallpapers:** pale and calm, small patterns, no dark lines, and the same white skirting board as `wall-cream-plaster`. Floppy is pink, so keep the rose one pale. **Evening Stars** is a soft dusk blue, not night.
- **Floors:** calm as well. Planks and tiles as large as those in `floor-warm-plank`.

**Attach** `art/home/starter-bed.webp` and `art/home/wardrobe-chest.webp` to 1 to 5, `art/home/doormat.webp` to 6, and `wall-cream-plaster.webp` and `floor-warm-plank.webp` to 7.

**Check:** lay each sheet's pieces in the room at the size in the table, with Floppy beside them, on the lightest and the darkest wallpaper. Show the owner sheet 1 before painting the rest.

The code can start once requests 1, 5, 6 and 7 are done. A piece without a painting simply gets no data file yet, and is added later without code.
