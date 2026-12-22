import '../models/dictionary_term.dart';

class DictionaryData {
  static const List<String> categories = [
    'All',
    'Steps (CFOP)',
    'OLL & PLL',
    'Pieces & Cues',
    'Notation & Moves',
    'Player Tips',
  ];

  static const List<DictionaryTerm> terms = [
    // =========================================================================
    // STEPS (CFOP)
    // =========================================================================
    DictionaryTerm(
      term: 'CFOP',
      fullName: 'Cross, F2L, OLL, PLL',
      category: 'Steps (CFOP)',
      explanation:
          'The most popular speedcubing method in the world (also called the Fridrich Method). You solve the cube in 4 stages: Cross, First 2 Layers (F2L), Orient Last Layer (OLL), and Permute Last Layer (PLL).',
      exampleTip:
          'Beginners usually learn Layer-by-Layer first, which is a simpler version of CFOP.',
    ),
    DictionaryTerm(
      term: 'Cross',
      fullName: 'White Cross (1st Step)',
      category: 'Steps (CFOP)',
      explanation:
          'Solving the 4 edge pieces around the bottom (White) center so they match both the bottom center and the 4 side centers.',
      exampleTip:
          'Always solve the Cross on the bottom so you can see the rest of the cube clearly.',
    ),
    DictionaryTerm(
      term: 'F2L',
      fullName: 'First Two Layers',
      category: 'Steps (CFOP)',
      explanation:
          'Solving the 1st-layer corners and 2nd-layer edges at the same time as matching pairs, instead of one layer at a time.',
      exampleTip:
          'In this app, Step 1 and Step 2 teach you the beginner way to finish F2L cleanly.',
    ),
    DictionaryTerm(
      term: 'LBL',
      fullName: 'Layer-by-Layer',
      category: 'Steps (CFOP)',
      explanation:
          'The classic beginner method: solve the 1st layer completely, then the 2nd (middle) layer edges, then the 3rd (last) layer.',
    ),

    // =========================================================================
    // OLL & PLL
    // =========================================================================
    DictionaryTerm(
      term: 'OLL',
      fullName: 'Orientation of the Last Layer',
      category: 'OLL & PLL',
      explanation:
          'Making the entire top face one solid color (Yellow when White is on the bottom) without worrying about the side colors yet. Full OLL has 57 cases; 2-Look OLL only needs 10.',
      exampleTip:
          'Step 3 in this app uses 2-Look OLL: first make the Yellow Cross (3 cases), then solve the corners (7 cases).',
    ),
    DictionaryTerm(
      term: 'PLL',
      fullName: 'Permutation of the Last Layer',
      category: 'OLL & PLL',
      explanation:
          'The final step of CFOP after OLL. The top face is already all Yellow, and PLL moves the top-layer corners and edges into their correct solved positions around the sides. There are 21 PLL cases total.',
      exampleTip:
          '2-Look PLL solves corners first (T/Y/Aa/E) and edges second (Ua/Ub/H/Z). Full PLL solves it in 1 algorithm!',
    ),
    DictionaryTerm(
      term: '2-Look OLL / PLL',
      fullName: 'Two-Step Last Layer',
      category: 'OLL & PLL',
      explanation:
          'A beginner-friendly shortcut for the last layer where you split OLL into 2 small steps (Cross + Corners) and PLL into 2 small steps (Corners + Edges) so you only need ~16 algorithms instead of 78.',
    ),
    DictionaryTerm(
      term: 'Sune',
      fullName: "R U R' U R U2 R'",
      category: 'OLL & PLL',
      explanation:
          'The most famous 7-move OLL algorithm. The top yellow pattern looks like a fish swimming toward the bottom-left.',
      exampleTip:
          'Its mirror/reverse is called Antisune (R U2 R\' U\' R U\' R\').',
    ),
    DictionaryTerm(
      term: 'Perm',
      fullName: 'Permutation Case (e.g. T-Perm, Ua-Perm)',
      category: 'OLL & PLL',
      explanation:
          'Short for Permutation. Each of the 21 PLL cases is named after a letter (H, Z, U, A, E, F, J, R, T, Y, V, N, G) based on the shape of its swap arrows.',
    ),
    DictionaryTerm(
      term: 'AUF',
      fullName: 'Adjust Upper Face',
      category: 'OLL & PLL',
      explanation:
          'Doing a U, U\', or U2 turn at the very end of a solve (or before an algorithm) to line up the top layer with the bottom 2 layers.',
      exampleTip:
          'If you finish a PLL and the top layer is off by 1 turn, just do U or U\' to finish!',
    ),

    // =========================================================================
    // PIECES & CUES
    // =========================================================================
    DictionaryTerm(
      term: 'Center Piece',
      fullName: '1-Sticker Middle Piece',
      category: 'Pieces & Cues',
      explanation:
          'The 6 center stickers never move relative to each other. They define what color each face must be when solved (e.g., White is always opposite Yellow on a standard cube).',
    ),
    DictionaryTerm(
      term: 'Edge Piece',
      fullName: '2-Sticker Piece',
      category: 'Pieces & Cues',
      explanation:
          'The 12 pieces between corners, each having 2 colors. Edges can be in the right spot but flipped backwards (a "flipped edge").',
    ),
    DictionaryTerm(
      term: 'Corner Piece',
      fullName: '3-Sticker Piece',
      category: 'Pieces & Cues',
      explanation:
          'The 8 corner pieces of the cube, each having 3 colors. Corners can be in the right slot but rotated wrong (a "twisted corner").',
    ),
    DictionaryTerm(
      term: 'Headlights',
      fullName: 'Matching Corner Pair',
      category: 'Pieces & Cues',
      explanation:
          'Two corner stickers on the same side face that share the same color (e.g., Red-?-Red). Used to recognize OLL and PLL cases like T-Perm, Aa-Perm, and all 4 G-Perms.',
      exampleTip:
          'J Perm tip: Always hold G-Perm headlights on the LEFT, then look for where the 2-sticker block is.',
    ),
    DictionaryTerm(
      term: 'Block / Bar',
      fullName: '2x1 or 3x1 Matching Stickers',
      category: 'Pieces & Cues',
      explanation:
          'A "block" is 2 matching adjacent stickers (corner + edge, like Green-Green). A "bar" is a full row of 3 matching stickers on one side (like in Ua/Ub/Ja/Jb/F-Perms).',
    ),

    // =========================================================================
    // NOTATION & MOVES
    // =========================================================================
    DictionaryTerm(
      term: "Prime (')",
      fullName: 'Counter-Clockwise Turn',
      category: 'Notation & Moves',
      explanation:
          'An apostrophe after a letter (like R\' or U\') means turn that face counter-clockwise (the opposite direction of the plain letter).',
      exampleTip:
          'Think: R = Right UP, R\' = Right DOWN. U = Top LEFT, U\' = Top RIGHT.',
    ),
    DictionaryTerm(
      term: 'Double Turn (2)',
      fullName: '180° Half-Turn',
      category: 'Notation & Moves',
      explanation:
          'A "2" after a letter (like U2, R2, F2, M2) means turn that layer twice (180 degrees). Direction doesn\'t matter because 180° left and 180° right end up in the same place!',
    ),
    DictionaryTerm(
      term: 'Wide Moves (r, u, f)',
      fullName: 'Two Layers Together',
      category: 'Notation & Moves',
      explanation:
          'Lowercase letters (like r, r\', u, u\') mean turn TWO layers together (the outer layer plus the middle slice next to it).',
    ),
    DictionaryTerm(
      term: "Slice Moves (M, M', M2)",
      fullName: 'Middle Layer Turns',
      category: 'Notation & Moves',
      explanation:
          'M turns the vertical middle slice between Left and Right. M follows L (down toward you), and M\' goes up away from you.',
      exampleTip:
          'M2 U M2 U2 M2 U M2 (H-Perm) is one of the fastest algorithms on a 3x3!',
    ),
    DictionaryTerm(
      term: 'Cube Rotations (x, y, z)',
      fullName: 'Whole-Cube Re-grip',
      category: 'Notation & Moves',
      explanation:
          'x rotates the whole cube like R (up), y rotates it like U (left), and z rotates it like F (clockwise).',
    ),
    DictionaryTerm(
      term: 'Sexy Move',
      fullName: "R U R' U'",
      category: 'Notation & Moves',
      explanation:
          'A famous 4-move trigger (Right up, Top left, Right down, Top right) used inside dozens of 1st-layer, OLL, and PLL algorithms.',
      exampleTip:
          'Repeating R U R\' U\' 6 times on a solved cube brings it right back to solved!',
    ),

    // =========================================================================
    // PLAYER TIPS
    // =========================================================================
    DictionaryTerm(
      term: 'Algorithm (Alg)',
      fullName: 'Memorized Move Sequence',
      category: 'Player Tips',
      explanation:
          'A fixed sequence of turns that moves specific pieces without messing up the parts you already solved.',
    ),
    DictionaryTerm(
      term: 'Inspection (15s)',
      fullName: 'WCA Pre-Solve Lookahead',
      category: 'Player Tips',
      explanation:
          'In official competitions, players get up to 15 seconds to inspect the scrambled cube and plan their Cross before starting the timer.',
    ),
    DictionaryTerm(
      term: 'PB & Sub-X',
      fullName: 'Personal Best & Speed Goals',
      category: 'Player Tips',
      explanation:
          'PB means Personal Best (your fastest single solve or average of 5). "Sub-30" or "Sub-20" means consistently solving in under 30 or 20 seconds.',
    ),
    DictionaryTerm(
      term: 'Corner Twist / Pop',
      fullName: 'Impossible Cube State',
      category: 'Player Tips',
      explanation:
          'If a single corner is twisted or a piece popped out and was put back wrong, the cube becomes mathematically unsolvable until you gently twist that corner back.',
      exampleTip:
          'If only 1 corner is twisted on your last layer and all other pieces are solved, gently twist that corner in place!',
    ),
  ];
}
