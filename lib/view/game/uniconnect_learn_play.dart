import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// UniConnect Learn & Play mini-game hub.
/// Add shared_preferences to pubspec.yaml, then open GameHubScreen().
class GameHubScreen extends StatefulWidget {
  const GameHubScreen({super.key});
  @override
  State<GameHubScreen> createState() => _GameHubScreenState();
}

class _GameHubScreenState extends State<GameHubScreen> {
  static const green = Color(0xFF16834A);
  static const darkGreen = Color(0xFF07552D);
  static const lime = Color(0xFFD8F36A);
  static const cream = Color(0xFFF6F8F1);
  bool loading = true;
  Map<String, int> levels = {};
  int xp = 0;

  final games = const [
    GameInfo('bug', 'Bug Hunter', 'Find the mistake in the code.', Icons.bug_report_rounded, Color(0xFFEAF7D5), 'Debugging'),
    GameInfo('maze', 'Logic Maze', 'Guide the robot with commands.', Icons.route_rounded, Color(0xFFE0F4E8), 'Algorithms'),
    GameInfo('binary', 'Binary Blitz', 'Crack binary numbers fast.', Icons.bolt_rounded, Color(0xFFFFF3C5), 'Binary'),
    GameInfo('clash', 'Code Clash', 'Quick-fire programming trivia.', Icons.sports_esports_rounded, Color(0xFFE9E5FF), 'Programming'),
    GameInfo('memory', 'Memory Match', 'Match terms with their meaning.', Icons.psychology_rounded, Color(0xFFFFE5D6), 'Computer science'),
    GameInfo('sql', 'SQL Detective', 'Choose the query that solves it.', Icons.search_rounded, Color(0xFFDDEEFF), 'Databases'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      xp = prefs.getInt('uc_games_xp') ?? 0;
      for (final g in games) {
        levels[g.id] = prefs.getInt('uc_game_${g.id}_level') ?? 1;
      }
      loading = false;
    });
    if (mounted) WidgetsBinding.instance.addPostFrameCallback((_) => _showWelcome());
  }

  Future<void> _showWelcome() async {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              height: 88, width: 88,
              decoration: const BoxDecoration(color: lime, shape: BoxShape.circle),
              child: const Icon(Icons.videogame_asset_rounded, color: darkGreen, size: 46),
            ),
            const SizedBox(height: 16),
            const Text('Welcome to Learn & Play!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: darkGreen)),
            const SizedBox(height: 10),
            const Text(
              'Play bite-sized games, sharpen your coding brain, earn XP and unlock new levels.\n\n'
              'Choose any game below. Your progress is saved on this device, so you can pick up where you left off!',
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.45, color: Color(0xFF5C685E), fontSize: 14)),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: green, foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Let’s play!', style: TextStyle(fontWeight: FontWeight.bold)),
            )),
          ]),
        ),
      ),
    );
  }

  Future<void> _openGame(GameInfo game) async {
    final unlocked = min(levels[game.id] ?? 1, 20);
    final selected = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text('${game.title} • Choose level', style: const TextStyle(color: darkGreen, fontWeight: FontWeight.w900)),
        content: SizedBox(
          width: 320,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (int lv = 1; lv <= unlocked; lv++)
                SizedBox(
                  width: 58,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: lv == unlocked ? lime : const Color(0xFFEAF7D5),
                      foregroundColor: darkGreen,
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: () => Navigator.pop(ctx, lv),
                    child: Text('$lv', style: const TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel'))],
      ),
    );
    if (selected == null || !mounted) return;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => GamePlayScreen(
      game: game, level: selected, onWin: (earned) async {
        final prefs = await SharedPreferences.getInstance();
        final next = min(selected + 1, 20);
        final key = 'uc_game_${game.id}_level';
        final saved = prefs.getInt(key) ?? 1;
        if (next > saved) await prefs.setInt(key, next);
        final newXp = (prefs.getInt('uc_games_xp') ?? 0) + earned;
        await prefs.setInt('uc_games_xp', newXp);
        if (mounted) setState(() { levels[game.id] = max(saved, next); xp = newXp; });
      },
    )));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(title: const Text('Learn & Play', style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: cream, foregroundColor: darkGreen, elevation: 0),
      body: loading ? const Center(child: CircularProgressIndicator(color: green)) :
      CustomScrollView(slivers: [
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [darkGreen, green], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('PLAY • LEARN • LEVEL UP', style: TextStyle(color: lime, letterSpacing: 1.1, fontSize: 11, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('Give your brain\na little workout!', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, height: 1.1)),
              const SizedBox(height: 16),
              Row(children: [
                _statPill(Icons.bolt, "$xp XP earned"),
                const SizedBox(width: 8),
                _statPill(Icons.games, '${games.length} mini games'),
              ]),
            ]),
          ),
        )),
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Pick your challenge', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: darkGreen)),
            Text('${games.length} games', style: const TextStyle(color: green, fontWeight: FontWeight.w700)),
          ]),
        )),
        SliverPadding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          sliver: SliverGrid(delegate: SliverChildBuilderDelegate((context, i) {
            final g = games[i]; final level = levels[g.id] ?? 1;
            return InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => _openGame(g),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE7EDE5)),
                  boxShadow: const [BoxShadow(color: Color(0x09000000), blurRadius: 10, offset: Offset(0, 4))]),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(width: 48, height: 48, decoration: BoxDecoration(color: g.tint, borderRadius: BorderRadius.circular(15)),
                    child: Icon(g.icon, color: darkGreen, size: 27)),
                  const Spacer(),
                  Text(g.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: darkGreen)),
                  const SizedBox(height: 4),
                  Text(g.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, height: 1.2, color: Color(0xFF667268))),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: Text('Level $level', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: green))),
                    const Icon(Icons.arrow_forward_rounded, size: 17, color: green)
                  ]),
                  const SizedBox(height: 5),
                  ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(
                    minHeight: 5, value: ((level - 1) % 20) / 20, backgroundColor: const Color(0xFFEAF0E8), color: green))
                ]),
              ),
            );
          }, childCount: games.length), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .83)),
        ),
      ]),
    );
  }

  Widget _statPill(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
    decoration: BoxDecoration(color: Colors.white.withOpacity(.16), borderRadius: BorderRadius.circular(30)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: lime, size: 16), const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))
    ]),
  );
}

class GameInfo {
  final String id, title, subtitle, category;
  final IconData icon;
  final Color tint;
  const GameInfo(this.id, this.title, this.subtitle, this.icon, this.tint, this.category);
}

class GamePlayScreen extends StatefulWidget {
  final GameInfo game;
  final int level;
  final Future<void> Function(int xp) onWin;
  const GamePlayScreen({super.key, required this.game, required this.level, required this.onWin});
  @override
  State<GamePlayScreen> createState() => _GamePlayScreenState();
}

class _GamePlayScreenState extends State<GamePlayScreen> {
  bool finished = false;
  bool busy = false;
  String? feedback;
  bool? correct;
  int attempts = 0;
  int matched = 0;
  late List<_MemoryCard> memoryCards;
  final List<String> commandChoices = ['⬆️ UP', '➡️ RIGHT', '⬇️ DOWN', '⬅️ LEFT'];
  late List<String> selectedCommands;

  @override
  void initState() {
    super.initState();
    selectedCommands = [];
    memoryCards = _newMemoryCards();
  }

  List<_MemoryCard> _newMemoryCards() {
    final pairs = _memoryPairs(widget.level);
    final cards = <_MemoryCard>[];
    for (var i = 0; i < pairs.length; i++) {
      cards.add(_MemoryCard(i, pairs[i][0]));
      cards.add(_MemoryCard(i, pairs[i][1]));
    }
    cards.shuffle(Random(widget.level * 37));
    return cards;
  }

  List<List<String>> _memoryPairs(int level) {
    const bank = [
      ['CPU', 'Processes instructions'],
      ['RAM', 'Temporary memory'],
      ['SQL', 'Database query language'],
      ['HTML', 'Web page structure'],
      ['CSS', 'Web page styling'],
      ['API', 'Software communication interface'],
      ['Git', 'Version control'],
      ['Loop', 'Repeats instructions'],
      ['Bug', 'An error in software'],
      ['IDE', 'Coding workspace'],
    ];
    final offset = (level - 1) % bank.length;
    return List.generate(4, (i) => bank[(offset + i) % bank.length]);
  }

  _Challenge _challenge() {
    final l = widget.level;
    switch (widget.game.id) {
      case 'bug':
        final data = [
          _Challenge('Which line has the bug?', ['print(\"Hello\")', 'pritn(\"Hello\")', 'name = \"Sam\"'], 1, 'The function is misspelled: print, not pritn.'),
          _Challenge('Find the incorrect line.', ['int age = 20;', 'if (age > 18) {', 'print(age)', '}'], 2, 'This example is missing a semicolon in languages that require it.'),
          _Challenge('Which line causes an index error?', ['items = [1, 2, 3]', 'print(items[0])', 'print(items[3])'], 2, 'A 3-item list has indexes 0, 1 and 2.'),
          _Challenge('Which loop condition causes one extra iteration?', ['i < 5', 'i == 5', 'i <= 5'], 2, 'Using <= 5 includes 5 too, so it runs 6 times when starting at zero.'),
        ];
        return data[(l - 1) % data.length];
      case 'binary':
        final n = (l * 3 + 5) % 16;
        final binary = n.toRadixString(2).padLeft(4, '0');
        final choices = [n.toString(), ((n + 3) % 16).toString(), ((n + 7) % 16).toString(), ((n + 11) % 16).toString()];
        choices.shuffle(Random(l * 19));
        return _Challenge('What decimal number is $binary in binary?', choices, choices.indexOf(n.toString()), 'Binary place values are 8, 4, 2, 1. Add the values where the digit is 1.');
      case 'sql':
        final data = [
          _Challenge('Which query gets every row from Students?', ['SELECT * FROM Students;', 'DELETE Students;', 'INSERT Students;'], 0, 'SELECT * reads rows from a table.'),
          _Challenge('Which query filters students older than 20?', ['SELECT age FROM Students;', 'SELECT * FROM Students WHERE age > 20;', 'UPDATE Students SET age = 20;'], 1, 'WHERE applies a condition to filter matching rows.'),
          _Challenge('Which query sorts names A to Z?', ['ORDER Students;', 'SELECT * FROM Students ORDER BY name ASC;', 'SELECT name DELETE;'], 1, 'ORDER BY name ASC sorts alphabetically.'),
          _Challenge('Which query counts all records?', ['COUNT(*) FROM Students;', 'SELECT COUNT(*) FROM Students;', 'SELECT SUM(name) Students;'], 1, 'COUNT(*) returns the number of rows.'),
        ];
        return data[(l - 1) % data.length];
      case 'clash':
        final data = [
          _Challenge('What does a variable store?', ['A value/data', 'Only pictures', 'A keyboard key'], 0, 'Variables hold values that your program can use.'),
          _Challenge('Which is a loop?', ['if', 'for', 'class'], 1, 'A for-loop repeats a block of code.'),
          _Challenge('What does HTML mainly do?', ['Style pages', 'Structure web content', 'Manage databases'], 1, 'HTML describes the structure and content of a web page.'),
          _Challenge('What is Git used for?', ['Version control', 'Drawing', 'Audio editing'], 0, 'Git tracks changes in your code.'),
          _Challenge('Which is a boolean value?', ['\"true\" text', 'true', '42'], 1, 'Boolean values are true or false.'),
        ];
        return data[(l - 1) % data.length];
      default:
        return _Challenge('Tap Continue to play this game.', ['Continue'], 0, 'Good luck!');
    }
  }

  List<String> _mazeSolution() {
    const routes = [
      ['➡️ RIGHT', '⬇️ DOWN', '➡️ RIGHT'],
      ['⬇️ DOWN', '➡️ RIGHT', '➡️ RIGHT'],
      ['➡️ RIGHT', '➡️ RIGHT', '⬆️ UP'],
      ['⬇️ DOWN', '⬇️ DOWN', '➡️ RIGHT'],
      ['⬅️ LEFT', '⬇️ DOWN', '⬅️ LEFT'],
    ];
    return routes[(widget.level - 1) % routes.length];
  }

  Future<void> _finish() async {
    if (finished || busy) return;
    setState(() { busy = true; finished = true; });
    final earned = 25 + (widget.level * 2);
    await widget.onWin(earned);
    if (mounted) setState(() => busy = false);
  }

  void _answer(int index, int answer) {
    if (finished) return;
    final c = _challenge();
    final isCorrect = answer == c.answer;
    setState(() { attempts++; correct = isCorrect; feedback = isCorrect ? 'Correct! ${c.explanation}' : 'Not quite—try again!'; });
    if (isCorrect) _finish();
  }

  void _checkMaze() {
    final solution = _mazeSolution();
    final ok = selectedCommands.length == solution.length && List.generate(solution.length, (i) => selectedCommands[i] == solution[i]).every((v) => v);
    setState(() { correct = ok; feedback = ok ? 'Nice algorithm! The robot reached the goal.' : 'That path did not reach the goal. Clear it and try again.'; });
    if (ok) _finish();
  }

  void _tapMemory(int index) {
    if (finished || memoryCards[index].matched || memoryCards[index].revealed) return;
    final unrevealed = memoryCards.where((c) => c.revealed && !c.matched).toList();
    if (unrevealed.length >= 2) return;
    var won = false;
    setState(() {
      memoryCards[index].revealed = true;
      final shown = memoryCards.where((c) => c.revealed && !c.matched).toList();
      if (shown.length == 2) {
        if (shown[0].pair == shown[1].pair) {
          shown[0].matched = shown[1].matched = true;
          matched += 1;
          if (matched == 4) {
            feedback = 'All pairs matched! Great memory.';
            correct = true;
            won = true;
          }
        } else {
          feedback = 'No match—try to remember these cards.';
          correct = false;
        }
      }
    });
    if (won) _finish();
  }


  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F1),
      appBar: AppBar(backgroundColor: const Color(0xFFF6F8F1), foregroundColor: const Color(0xFF07552D),
        elevation: 0, title: Text(g.title, style: const TextStyle(fontWeight: FontWeight.w800))),
      body: SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
        child: Column(children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(g.category.toUpperCase(), style: const TextStyle(color: Color(0xFF16834A), letterSpacing: 1, fontSize: 11, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('LEVEL ${widget.level}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF07552D))),
            ])),
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: const Color(0xFFD8F36A), borderRadius: BorderRadius.circular(30)),
              child: Text('+${25 + widget.level * 2} XP', style: const TextStyle(color: Color(0xFF07552D), fontWeight: FontWeight.w900)))
          ]),
          const SizedBox(height: 12),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: const LinearProgressIndicator(value: 0.5, minHeight: 7, color: Color(0xFF16834A), backgroundColor: Color(0xFFE1E9DE))),
          const SizedBox(height: 18),
          Expanded(child: SingleChildScrollView(child: _gameContent())),
          if (finished) _winPanel(),
        ]),
      )),
    );
  }

  Widget _gameContent() {
    switch (widget.game.id) {
      case 'memory': return _memoryContent();
      case 'maze': return _mazeContent();
      default: return _questionContent();
    }
  }

  Widget _questionContent() {
    final c = _challenge();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _introCard(widget.game.icon, widget.game.title, _gameInstruction()),
      const SizedBox(height: 14),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
        child: Text(c.question, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF07552D), height: 1.25))),
      const SizedBox(height: 12),
      ...List.generate(c.options.length, (i) => Padding(padding: const EdgeInsets.only(bottom: 9), child: _optionButton(c.options[i], () => _answer(i, c.answer)))),
      if (feedback != null) _feedbackBox(),
    ]);
  }

  Widget _mazeContent() {
    final solution = _mazeSolution();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _introCard(Icons.route_rounded, 'Logic Maze', 'Move the robot to the ⭐ goal. Add the commands in the right order, then run your program.'),
      const SizedBox(height: 14),
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
        child: Column(children: [
          const Text('🤖  Robot', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Commands needed: ${solution.length}', style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 14),
          Container(height: 110, width: double.infinity, decoration: BoxDecoration(color: const Color(0xFFEAF7D5), borderRadius: BorderRadius.circular(16)),
            child: Center(child: Text(selectedCommands.isEmpty ? '⬜  ⬜  ⭐\n⬜  🤖  ⬜\n⬜  ⬜  ⬜' : 'Commands queued:\n${selectedCommands.join('   ')}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 23, height: 1.6)))),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: commandChoices.map((cmd) => ActionChip(
            backgroundColor: const Color(0xFFD8F36A), label: Text(cmd, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF07552D))),
            onPressed: finished || selectedCommands.length >= solution.length ? null : () => setState(() => selectedCommands.add(cmd)),
          )).toList()),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: finished ? null : () => setState(() { selectedCommands.clear(); feedback = null; correct = null; }),
              child: const Text('Clear path'))),
            const SizedBox(width: 10),
            Expanded(child: FilledButton(onPressed: finished ? null : _checkMaze,
              style: FilledButton.styleFrom(backgroundColor: const Color(0xFF16834A)), child: const Text('Run commands'))),
          ]),
          if (feedback != null) _feedbackBox(),
        ]),
      ),
    ]);
  }

  Widget _memoryContent() {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _introCard(Icons.psychology_rounded, 'Memory Match', 'Flip two cards at a time. Match each computer term with its definition. Tap again to turn mismatched cards down.'),
      const SizedBox(height: 12),
      GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: memoryCards.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 1.55, crossAxisSpacing: 10, mainAxisSpacing: 10),
        itemBuilder: (_, i) {
          final card = memoryCards[i];
          return InkWell(onTap: () {
            final visible = memoryCards.where((c) => c.revealed && !c.matched).toList();
            if (visible.length == 2) {
              // Reset the previous mismatch before accepting another tap.
              if (visible[0].pair != visible[1].pair) setState(() { visible[0].revealed = visible[1].revealed = false; });
            }
            _tapMemory(i);
          }, borderRadius: BorderRadius.circular(15),
            child: Container(alignment: Alignment.center, padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(color: card.matched ? const Color(0xFFD8F36A) : card.revealed ? Colors.white : const Color(0xFF16834A),
                borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFFE1E9DE))),
              child: Text(card.revealed || card.matched ? card.text : '❔', textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: card.text.length > 18 ? 12 : 16,
                  color: card.revealed || card.matched ? const Color(0xFF07552D) : Colors.white))));
        }),
      const SizedBox(height: 10),
      Text('$matched / 4 pairs found', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF16834A))),
      if (feedback != null) _feedbackBox(),
    ]);
  }

  String _gameInstruction() {
    switch (widget.game.id) {
      case 'bug': return 'Read the code carefully. Tap the line or option that contains the bug.';
      case 'binary': return 'Convert the binary number into decimal. Choose your answer!';
      case 'sql': return 'Read the task and choose the SQL query that gives the correct result.';
      case 'clash': return 'Quick question! Choose the correct answer to earn XP.';
      default: return 'Complete the challenge to earn XP.';
    }
  }

  Widget _introCard(IconData icon, String title, String text) => Container(
    padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: const Color(0xFFD8F36A), borderRadius: BorderRadius.circular(21)),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 30, color: const Color(0xFF07552D)), const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF07552D), fontSize: 16)),
        const SizedBox(height: 5), Text(text, style: const TextStyle(color: Color(0xFF31543A), height: 1.35, fontSize: 13))
      ]))
    ]),
  );

  Widget _optionButton(String text, VoidCallback action) => SizedBox(width: double.infinity,
    child: ElevatedButton(onPressed: finished ? null : action,
      style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF07552D),
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 13), elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE1E9DE))),
        ),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))));

  Widget _feedbackBox() => Container(margin: const EdgeInsets.only(top: 12), padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: correct == true ? const Color(0xFFE5F5D0) : const Color(0xFFFFE9D9), borderRadius: BorderRadius.circular(14)),
    child: Text(feedback!, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.35, color: Color(0xFF38503A))));

  Widget _winPanel() => Container(margin: const EdgeInsets.only(top: 12), padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: const Color(0xFF07552D), borderRadius: BorderRadius.circular(20)),
    child: Column(children: [
      const Text('🎉 LEVEL COMPLETE!', style: TextStyle(color: Color(0xFFD8F36A), fontWeight: FontWeight.w900, fontSize: 18)),
      const SizedBox(height: 6), Text('+${25 + widget.level * 2} XP earned', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12), SizedBox(width: double.infinity, child: FilledButton(
        onPressed: () => Navigator.pop(context), style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD8F36A), foregroundColor: const Color(0xFF07552D)),
        child: const Text('Back to games', style: TextStyle(fontWeight: FontWeight.w900))))
    ]));

  @override
  void dispose() {
    super.dispose();
  }
}

class _Challenge {
  final String question, explanation;
  final List<String> options;
  final int answer;
  _Challenge(this.question, this.options, this.answer, this.explanation);
}
class _MemoryCard {
  final int pair;
  final String text;
  bool revealed = false, matched = false;
  _MemoryCard(this.pair, this.text);
}

