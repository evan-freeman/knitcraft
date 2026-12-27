import Foundation

enum SeedGuides {
    static let guides: [KnittingGuide] = [
        // 1. Reading a Yarn Label
        KnittingGuide(
            id: UUID(uuidString: "40000000-0000-4000-8000-000000000001")!,
            title: "Reading a Yarn Label & Matching Needles",
            subtitle: "Decode weight symbols, yardage, dye lots, and care icons before buying.",
            skillLevel: .beginner,
            estimatedMinutes: 5,
            visualStyle: .yarnLabel,
            accentHex: "C78D3B",
            materialsNeeded: ["Any skein of yarn with its paper band", "Matching knitting needles"],
            steps: [
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000101")!,
                    stepNumber: 1,
                    title: "Find the CYC Weight Number",
                    instruction: "Look for the tiny yarn-skein icon printed with a number from 0 (Lace) to 7 (Jumbo). Weight #4 (Worsted) is the easiest starting point for new knitters.",
                    tip: "If two yarns share the same weight number and gauge, you can usually substitute them."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000102")!,
                    stepNumber: 2,
                    title: "Check Recommended Needle Size",
                    instruction: "A crossed-needles icon lists both metric (mm) and US sizes. Start in the middle of the suggested range for your test swatch.",
                    tip: "Loose knitters go down one size; tight knitters go up one size."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000103")!,
                    stepNumber: 3,
                    title: "Read the Gauge Square",
                    instruction: "The 4x4 inch (10x10 cm) box tells you how many stitches wide and rows tall the yarn produces on the suggested needle size."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000104")!,
                    stepNumber: 4,
                    title: "Match Your Dye Lot",
                    instruction: "When buying multiple skeins for one project, verify the printed Dye Lot code matches on every band so shades stay uniform across your fabric.",
                    tip: "Save one band in your project bag or record the dye lot inside KnitCraft Stash."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000105")!,
                    stepNumber: 5,
                    title: "Check Fiber & Care Symbols",
                    instruction: "Superwash wool and cotton can handle gentle machine washing, while pure alpaca, mohair, and cashmere require cool hand washing and flat drying."
                )
            ],
            commonMistakes: [
                "Buying skeins by grams alone without comparing yardage or meters.",
                "Mixing dye lots mid-sweater without alternating skeins every two rows.",
                "Skipping a washed gauge swatch for fitted garments."
            ]
        ),

        // 2. Long-Tail Cast On
        KnittingGuide(
            id: UUID(uuidString: "40000000-0000-4000-8000-000000000002")!,
            title: "Long-Tail Cast On",
            subtitle: "Build a smooth, stretchy foundation edge ready for any pattern.",
            skillLevel: .beginner,
            estimatedMinutes: 10,
            visualStyle: .castOn,
            accentHex: "B85D43",
            materialsNeeded: ["Worsted weight wool yarn", "US 8 / 5.0 mm needles"],
            steps: [
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000201")!,
                    stepNumber: 1,
                    title: "Measure Your Yarn Tail",
                    instruction: "Pull roughly 1 inch of tail per stitch you plan to cast on, plus 6 extra inches for weaving in. For 30 stitches, measure about 36 inches.",
                    tip: "For thick bulky yarn, wrap the yarn around your needle once per stitch instead to gauge length."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000202")!,
                    stepNumber: 2,
                    title: "Make & Place a Slip Knot",
                    instruction: "Tie a loose slip knot at that measured point, slide it onto one needle, and pull snugly—not tight—so it glides freely."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000203")!,
                    stepNumber: 3,
                    title: "Form the Slingshot Grip",
                    instruction: "Hold the tail over your left thumb and working yarn over your left index finger. Catch both strands gently with your remaining three fingers."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000204")!,
                    stepNumber: 4,
                    title: "Scoop Under the Thumb Loop",
                    instruction: "Point the needle tip downward, then scoop upward underneath the front strand lying along your thumb."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000205")!,
                    stepNumber: 5,
                    title: "Catch Index Strand & Pull Through",
                    instruction: "Reach across to grab the working strand from your index finger, pull it back down through the thumb loop, and release your thumb."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000206")!,
                    stepNumber: 6,
                    title: "Snug Evenly & Repeat",
                    instruction: "Spread thumb and index apart to snug the new stitch comfortably onto the shaft. Leave one needle width of space between loops for elasticity."
                )
            ],
            commonMistakes: [
                "Pulling cast-on stitches drum-tight so the first row is hard to enter.",
                "Running out of tail yarn—always give yourself an extra 6–8 inches.",
                "Forgetting that the initial slip knot usually counts as stitch #1."
            ]
        ),

        // 3. The Knit Stitch & Garter Stitch
        KnittingGuide(
            id: UUID(uuidString: "40000000-0000-4000-8000-000000000003")!,
            title: "The Knit Stitch & Garter Stitch",
            subtitle: "Master the core stitch and turn every row into plush, flat garter fabric.",
            skillLevel: .beginner,
            estimatedMinutes: 10,
            visualStyle: .garter,
            accentHex: "5E7A66",
            materialsNeeded: ["Cast-on swatch of 20 sts", "US 8 / 5.0 mm needles"],
            steps: [
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000301")!,
                    stepNumber: 1,
                    title: "Position the Needles",
                    instruction: "Hold the needle with stitches in your left hand and the empty needle in your right. Keep the working yarn behind your work."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000302")!,
                    stepNumber: 2,
                    title: "Enter Front to Back",
                    instruction: "Slide the right needle tip upward through the front leg of the first left-hand stitch so the needles form an X behind the loop."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000303")!,
                    stepNumber: 3,
                    title: "Wrap the Yarn",
                    instruction: "Bring the working yarn counter-clockwise around the back right needle tip so it rests tucked inside the X."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000304")!,
                    stepNumber: 4,
                    title: "Pull the New Loop Forward",
                    instruction: "Draw the right needle tip back through the old stitch while keeping the new wrapped loop steady against its shaft."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000305")!,
                    stepNumber: 5,
                    title: "Slide Off & Turn",
                    instruction: "Slip the completed old stitch off the left needle tip. Repeat across the row, then swap hands and knit every stitch back to create garter ridges.",
                    tip: "Count every garter ridge on one side—1 ridge equals 2 knit rows!"
                )
            ],
            commonMistakes: [
                "Working stitches at the very tip instead of letting the tapered barrel size each loop.",
                "Accidentally wrapping the working yarn over the needle at the start of a row, creating extra stitches.",
                "Pulling yarn in front by mistake before knitting the first stitch."
            ]
        ),

        // 4. The Purl Stitch & Stockinette
        KnittingGuide(
            id: UUID(uuidString: "40000000-0000-4000-8000-000000000004")!,
            title: "The Purl Stitch & Stockinette",
            subtitle: "Pair knits and purls to unlock classic smooth V-shaped sweater fabric.",
            skillLevel: .beginner,
            estimatedMinutes: 10,
            visualStyle: .stockinette,
            accentHex: "4E6070",
            materialsNeeded: ["Swatch of 20 sts", "US 8 / 5.0 mm needles"],
            steps: [
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000401")!,
                    stepNumber: 1,
                    title: "Bring Yarn to the Front",
                    instruction: "Unlike a knit stitch, purling starts with the working yarn resting strictly in front of both needles facing you."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000402")!,
                    stepNumber: 2,
                    title: "Enter Right to Left",
                    instruction: "Slide the right needle tip downward from right to left through the front leg of the first stitch so the right needle sits in front of the left."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000403")!,
                    stepNumber: 3,
                    title: "Wrap Counter-Clockwise",
                    instruction: "Sweep the working yarn up over and around the front right needle tip counter-clockwise, then bring it down between the needles."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000404")!,
                    stepNumber: 4,
                    title: "Push Loop Back & Slip Off",
                    instruction: "Tilt the right tip gently toward the back to push the new loop through, then slide the old stitch off the left needle."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000405")!,
                    stepNumber: 5,
                    title: "Alternate Rows for Stockinette",
                    instruction: "Knit every Right Side (RS) row and purl every Wrong Side (WS) row. Smooth V's appear on the front and wavy bumps gather on the back.",
                    tip: "Pure stockinette always curls at the edges—frame scarves with 4+ stitches of garter or ribbing!"
                )
            ],
            commonMistakes: [
                "Wrapping purl stitches clockwise, which twists loops on the following row.",
                "Leaving yarn in front when transitioning from a purl to a knit stitch (move yarn *between* the needle tips).",
                "Using pure stockinette without a border on flat scarves."
            ]
        ),

        // 5. Basic Bind Off
        KnittingGuide(
            id: UUID(uuidString: "40000000-0000-4000-8000-000000000005")!,
            title: "Basic Bind Off (Casting Off)",
            subtitle: "Secure your finished edge cleanly so stitches never unravel.",
            skillLevel: .beginner,
            estimatedMinutes: 8,
            visualStyle: .bindOff,
            accentHex: "7A546E",
            materialsNeeded: ["Finished practice swatch", "Scissors", "Tapestry needle"],
            steps: [
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000501")!,
                    stepNumber: 1,
                    title: "Knit the First Two Stitches",
                    instruction: "Work two stitches normally onto the right needle. Pull them slightly looser than usual for a flexible edge."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000502")!,
                    stepNumber: 2,
                    title: "Lift the First Stitch Over",
                    instruction: "Insert your left needle tip into the front of the *first* (rightmost) stitch on the right needle and gently lift it up and over the second stitch, dropping it off the tip."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000503")!,
                    stepNumber: 3,
                    title: "Knit One, Pass One Over",
                    instruction: "You now have 1 stitch on the right needle. Knit 1 more stitch, lift the back stitch over the front, and repeat across the row.",
                    tip: "If your bind-off feels tight, hold a needle one or two sizes larger in your right hand."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000504")!,
                    stepNumber: 4,
                    title: "Cut Yarn & Pull Tail Through",
                    instruction: "When 1 final loop remains, cut the yarn leaving a 6-inch tail. Lift the needle straight up so the tail draws completely through the loop to lock it."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000505")!,
                    stepNumber: 5,
                    title: "Weave In Tails Invisibly",
                    instruction: "Thread the tail onto a bent-tip tapestry needle and follow the curved path of 4–5 stitches on the wrong side before trimming close."
                )
            ],
            commonMistakes: [
                "Binding off too tightly, causing the top edge to cinch narrower than the body.",
                "Cutting the yarn tail too short to weave securely.",
                "Passing the wrong stitch over when distracted."
            ]
        ),

        // 6. Ribbing & Changing Yarn Colors
        KnittingGuide(
            id: UUID(uuidString: "40000000-0000-4000-8000-000000000601")!,
            title: "1x1 & 2x2 Ribbing + Changing Colors",
            subtitle: "Create stretchy cuffs and brims, and join new skeins seamlessly.",
            skillLevel: .easy,
            estimatedMinutes: 12,
            visualStyle: .ribbing,
            accentHex: "4D5D4E",
            materialsNeeded: ["2 colors of worsted yarn", "US 7 or 8 needles"],
            steps: [
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000601")!,
                    stepNumber: 1,
                    title: "Read Your Knitting",
                    instruction: "Learn to spot knit columns (smooth V's) versus purl columns (horizontal bumps). In ribbing, you knit the V's and purl the bumps."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000602")!,
                    stepNumber: 2,
                    title: "Work 1x1 or 2x2 Sequence",
                    instruction: "For 1x1 ribbing cast on an even number and work *k1, p1*. For loftier 2x2 ribbing cast on a multiple of 4 and work *k2, p2*."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000603")!,
                    stepNumber: 3,
                    title: "Move Yarn Between Needles",
                    instruction: "Switching from knit to purl? Bring yarn forward *between* the needle tips—never up and over the top shaft, which creates an accidental yarn-over.",
                    tip: "Give the first purl after every knit a tiny tug to keep knit columns crisp."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000604")!,
                    stepNumber: 4,
                    title: "Join a New Skein or Stripe",
                    instruction: "At the edge of a Right Side row, drop the old yarn leaving a 6-inch tail and simply wrap the new color over the needle to knit the next stitch."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000605")!,
                    stepNumber: 5,
                    title: "Balance Both Tails",
                    instruction: "After knitting 2 more rows, gently snug the old and new tails together on the back side and weave each in opposite directions."
                )
            ],
            commonMistakes: [
                "Carrying the yarn over the top of the needle between k and p, increasing stitch count.",
                "Knotting yarn ends tightly in the middle of a row instead of weaving tails along the edge.",
                "Using the same needle size for hat ribbing when the pattern drops down 1–2 sizes."
            ]
        ),

        // 7. Shaping: Increases & Decreases
        KnittingGuide(
            id: UUID(uuidString: "40000000-0000-4000-8000-000000000701")!,
            title: "Shaping: Increases & Decreases",
            subtitle: "Master KFB, M1L/M1R, K2tog, and SSK to sculpt sweaters, hats, and shawls.",
            skillLevel: .intermediate,
            estimatedMinutes: 15,
            visualStyle: .shaping,
            accentHex: "845F74",
            materialsNeeded: ["Worsted swatch", "2 locking stitch markers"],
            steps: [
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000701")!,
                    stepNumber: 1,
                    title: "KFB (Knit Front and Back)",
                    instruction: "Knit into the front leg of a stitch, leave it on the left needle, then knit into its back leg before sliding it off. Creates 1 sturdy stitch with a tiny purl bar."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000702")!,
                    stepNumber: 2,
                    title: "M1L & M1R (Invisible Raglan Increases)",
                    instruction: "Lift the horizontal strand between two stitches. For M1L lift from front to back and knit through the back loop; for M1R lift from back to front and knit through the front loop.",
                    tip: "Mnemonic: Front = Left (M1L leans left); Rear = Right (M1R leans right)."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000703")!,
                    stepNumber: 3,
                    title: "K2tog (Right-Leaning Decrease)",
                    instruction: "Insert the right needle through the front legs of two stitches simultaneously as if to knit, wrap yarn, and pull through both. Smooth and fast!"
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000704")!,
                    stepNumber: 4,
                    title: "SSK (Left-Leaning Decrease)",
                    instruction: "Slip 1 stitch knitwise, slip the next stitch knitwise, return both to the left needle facing the opposite direction, and knit them together through the back loops."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000705")!,
                    stepNumber: 5,
                    title: "Mirror Your Shaping",
                    instruction: "Place matching increases or decreases 1–2 stitches inside each edge so raglan lines and beanie crowns lean inward cleanly toward the center."
                )
            ],
            commonMistakes: [
                "Knitting an M1 bar untwisted, leaving an unintentional eyelet hole.",
                "Pairing two K2togs together instead of mirroring with an SSK on opposite sides of a neckline.",
                "Forgetting to update stitch count after every shaping row."
            ]
        ),

        // 8. Knitting in the Round & Wet Blocking
        KnittingGuide(
            id: UUID(uuidString: "40000000-0000-4000-8000-000000000801")!,
            title: "Knitting in the Round & Wet Blocking",
            subtitle: "Go seamless for hats and socks, then polish your finished piece like a pro.",
            skillLevel: .intermediate,
            estimatedMinutes: 15,
            visualStyle: .round,
            accentHex: "5C7D94",
            materialsNeeded: ["16\" circular needle", "1 stitch marker", "Wool wash & clean towels"],
            steps: [
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000801")!,
                    stepNumber: 1,
                    title: "Cast On & Check for Twists",
                    instruction: "Set the circular needle flat on a table and trace the cast-on bumps so every single bump faces inward around the loop before joining."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000802")!,
                    stepNumber: 2,
                    title: "Place Marker & Join",
                    instruction: "Slip a stitch marker onto your right needle tip to mark the Beginning of Round (BOR), then knit straight into the very first cast-on stitch."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000803")!,
                    stepNumber: 3,
                    title: "Spiral Stockinette",
                    instruction: "When knitting in the round you always face the outside of the fabric—so knitting every single stitch creates smooth stockinette with zero purling!"
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000804")!,
                    stepNumber: 4,
                    title: "Soak in Cool Water",
                    instruction: "Fill a clean basin with cool water and a splash of no-rinse wool wash. Submerge your finished knit for 15–20 minutes without agitating.",
                    tip: "Never wring wool—hot water plus rubbing causes irreversible felting."
                ),
                GuideStep(
                    id: UUID(uuidString: "41000000-0000-4000-8000-000000000805")!,
                    stepNumber: 5,
                    title: "Roll & Pin Flat",
                    instruction: "Roll the damp piece inside a clean bath towel, step gently to press excess water out, then smooth or pin to exact dimensions on foam mats until dry."
                )
            ],
            commonMistakes: [
                "Creating a permanent Möbius twist by joining stitches without checking the cast-on edge first.",
                "Hanging wet wool garments on a hanger, stretching the shoulders out of shape.",
                "Skipping blocking—even uneven tension softens dramatically after one calm soak."
            ]
        )
    ]

    static let stitchPatterns: [StitchPattern] = [
        StitchPattern(
            id: UUID(uuidString: "42000000-0000-4000-8000-000000000001")!,
            name: "Garter Stitch",
            skillLevel: .beginner,
            stitchMultiple: "Any number of sts",
            rowRepeatCount: 1,
            isReversible: true,
            visualStyle: .garter,
            accentHex: "5E7A66",
            description: "Soft, squishy horizontal ridges that lie completely flat without curling—identical on both front and back.",
            rowInstructions: [
                "Worked flat — Every row: Knit all stitches.",
                "Worked in the round — Rnd 1: Knit all. Rnd 2: Purl all."
            ],
            bestFor: ["First scarves", "Blanket borders", "Baby sweaters", "Washcloths"]
        ),
        StitchPattern(
            id: UUID(uuidString: "42000000-0000-4000-8000-000000000002")!,
            name: "Stockinette Stitch",
            skillLevel: .beginner,
            stitchMultiple: "Any number of sts",
            rowRepeatCount: 2,
            isReversible: false,
            visualStyle: .stockinette,
            accentHex: "4E6070",
            description: "Iconic smooth columns of V's on the right side and rippled purl bumps on the wrong side.",
            rowInstructions: [
                "Row 1 (RS): Knit all stitches.",
                "Row 2 (WS): Purl all stitches.",
                "Worked in the round — Every round: Knit all stitches."
            ],
            bestFor: ["Sweaters", "Socks", "Fair Isle colorwork", "Beanie bodies"]
        ),
        StitchPattern(
            id: UUID(uuidString: "42000000-0000-4000-8000-000000000003")!,
            name: "2x2 Ribbing",
            skillLevel: .easy,
            stitchMultiple: "Multiple of 4 sts",
            rowRepeatCount: 1,
            isReversible: true,
            visualStyle: .ribbing,
            accentHex: "B85D43",
            description: "Deeply elastic vertical ridges with plush rebound that hug wrists, waistbands, and brows comfortably.",
            rowInstructions: [
                "Row 1 (RS): *k2, p2*; repeat from * to end.",
                "Row 2 (WS): *k2, p2*; repeat from * to end (knit the knits, purl the purls)."
            ],
            bestFor: ["Hat brims", "Sweater cuffs", "Necklines", "Tailored scarves"]
        ),
        StitchPattern(
            id: UUID(uuidString: "42000000-0000-4000-8000-000000000004")!,
            name: "Seed Stitch",
            skillLevel: .easy,
            stitchMultiple: "Odd number of sts (flat)",
            rowRepeatCount: 1,
            isReversible: true,
            visualStyle: .seed,
            accentHex: "C78D3B",
            description: "Crisp alternating pearls of knit and purl bumps that resemble scattered seeds and never curl at edges.",
            rowInstructions: [
                "Cast on an odd number of stitches.",
                "Every row: *k1, p1*; repeat to last stitch, k1."
            ],
            bestFor: ["Dishcloths", "Blanket borders", "Infinity scarves", "Coasters"]
        ),
        StitchPattern(
            id: UUID(uuidString: "42000000-0000-4000-8000-000000000005")!,
            name: "Basketweave Stitch",
            skillLevel: .intermediate,
            stitchMultiple: "Multiple of 8 sts + 5",
            rowRepeatCount: 8,
            isReversible: false,
            visualStyle: .basketweave,
            accentHex: "7A5E48",
            description: "Woven checkerboard texture alternating blocks of smooth stockinette and bumpy reverse stockinette.",
            rowInstructions: [
                "Row 1 (RS): Knit all.",
                "Row 2 (WS): k5, *p3, k5*; repeat across.",
                "Row 3 (RS): p5, *k3, p5*; repeat across.",
                "Row 4 (WS): Same as Row 2.",
                "Row 5 (RS): Knit all.",
                "Row 6 (WS): k1, *p3, k5*; repeat to last 4 sts, p3, k1.",
                "Row 7 (RS): p1, *k3, p5*; repeat to last 4 sts, k3, p1.",
                "Row 8 (WS): Same as Row 6."
            ],
            bestFor: ["Heirloom throws", "Structured pillows", "Kitchen towels", "Totes"]
        ),
        StitchPattern(
            id: UUID(uuidString: "42000000-0000-4000-8000-000000000006")!,
            name: "6-Stitch Rope Cable",
            skillLevel: .intermediate,
            stitchMultiple: "6 cable sts framed by purls",
            rowRepeatCount: 6,
            isReversible: false,
            visualStyle: .cable,
            accentHex: "7A546E",
            description: "Classic sculptural twisted rope column framed by reverse stockinette gutters for dramatic depth.",
            rowInstructions: [
                "Row 1 (RS): p2, k6, p2.",
                "Row 2 (WS): k2, p6, k2.",
                "Row 3 (RS): p2, slip 3 sts to CN held in front, k3, k3 from CN, p2.",
                "Row 4 (WS): k2, p6, k2.",
                "Row 5 (RS): p2, k6, p2.",
                "Row 6 (WS): k2, p6, k2."
            ],
            bestFor: ["Cabled sweaters", "Winter beanies", "Statement throws", "Mittens"]
        )
    ]

    static let abbreviations: [KnittingAbbreviation] = [
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000001")!, code: "CO", fullName: "Cast On", explanation: "Form the starting foundation loops on your needle.", category: "Foundations"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000002")!, code: "BO", fullName: "Bind Off (Cast Off)", explanation: "Close and secure stitches along your finished edge.", category: "Foundations"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000003")!, code: "k", fullName: "Knit", explanation: "Work a standard knit stitch with working yarn in back.", category: "Core Stitches"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000004")!, code: "p", fullName: "Purl", explanation: "Work a standard purl stitch with working yarn in front.", category: "Core Stitches"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000005")!, code: "st(s)", fullName: "Stitch(es)", explanation: "One or more individual loops held on the knitting needle.", category: "Foundations"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000006")!, code: "RS", fullName: "Right Side", explanation: "The public-facing outer side of your garment or fabric.", category: "Orientation"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000007")!, code: "WS", fullName: "Wrong Side", explanation: "The inside or back surface of your knitting.", category: "Orientation"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000008")!, code: "k2tog", fullName: "Knit Two Together", explanation: "Right-leaning decrease: knit through 2 stitches at once.", category: "Decreases"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000009")!, code: "ssk", fullName: "Slip, Slip, Knit", explanation: "Left-leaning decrease: slip 2 sts knitwise, return, knit through back loops.", category: "Decreases"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000010")!, code: "p2tog", fullName: "Purl Two Together", explanation: "Purl through 2 stitches at once on the wrong side to decrease 1.", category: "Decreases"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000011")!, code: "yo", fullName: "Yarn Over", explanation: "Bring yarn over the needle before the next stitch to add 1 eyelet stitch.", category: "Increases"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000012")!, code: "kfb", fullName: "Knit Front and Back", explanation: "Knit into front leg and back leg of the same stitch (+1 st).", category: "Increases"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000013")!, code: "m1l", fullName: "Make One Left", explanation: "Lift strand front-to-back between stitches and knit through back loop.", category: "Increases"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000014")!, code: "m1r", fullName: "Make One Right", explanation: "Lift strand back-to-front between stitches and knit through front loop.", category: "Increases"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000015")!, code: "sl1", fullName: "Slip One", explanation: "Move one stitch from left needle to right needle without working it.", category: "Core Stitches"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000016")!, code: "psso", fullName: "Pass Slipped Stitch Over", explanation: "Lift previously slipped stitch over the stitch just knit to decrease.", category: "Decreases"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000017")!, code: "pm", fullName: "Place Marker", explanation: "Hang a stitch marker on the right needle to track rounds or shaping.", category: "Markers & Repeats"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000018")!, code: "sm", fullName: "Slip Marker", explanation: "Slide an existing stitch marker from the left needle to the right needle.", category: "Markers & Repeats"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000019")!, code: "rep", fullName: "Repeat", explanation: "Work the specified sequence again across the row or pattern.", category: "Markers & Repeats"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000020")!, code: "CN", fullName: "Cable Needle", explanation: "Short auxiliary needle holding cable stitches temporarily off-line.", category: "Cables & Texture"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000021")!, code: "C4F", fullName: "Cable 4 Front", explanation: "Slip 2 sts to CN held in front, k2, then k2 from CN (left-crossing twist).", category: "Cables & Texture"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000022")!, code: "C4B", fullName: "Cable 4 Back", explanation: "Slip 2 sts to CN held in back, k2, then k2 from CN (right-crossing twist).", category: "Cables & Texture"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000023")!, code: "tbl", fullName: "Through Back Loop", explanation: "Enter the back leg of a stitch rather than the front to twist or untwist.", category: "Cables & Texture"),
        KnittingAbbreviation(id: UUID(uuidString: "43000000-0000-4000-8000-000000000024")!, code: "wyif", fullName: "With Yarn in Front", explanation: "Keep the working yarn positioned in front of your needles while slipping.", category: "Orientation")
    ]

    static func abbreviation(code: String) -> KnittingAbbreviation? {
        abbreviations.first { $0.code.caseInsensitiveCompare(code) == .orderedSame }
    }
}
