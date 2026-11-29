import 'package:flutter/material.dart';

void main() {
  runApp(const FitnessCaloriesApp());
}

class FitnessCaloriesApp extends StatelessWidget {
  const FitnessCaloriesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'برنامج التخسيس الشامل',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00BCD4),
          brightness: Brightness.dark,
          surface: const Color(0xFF1A2226),
        ),
        textTheme: Typography.whiteMountainView.copyWith(
          displayLarge: Typography.whiteMountainView.displayLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          bodyMedium: Typography.whiteMountainView.bodyMedium?.copyWith(
            color: const Color(0xFFB0BEC5),
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double calories = 0;
  double dailyGoal = 1500;

  final TextEditingController _goalController = TextEditingController(
    text: '1500',
  );
  final TextEditingController _ageController = TextEditingController(
    text: '24',
  );
  final TextEditingController _weightController = TextEditingController(
    text: '80',
  );
  final TextEditingController _heightController = TextEditingController(
    text: '170',
  );

  bool _isMale = true;
  double _activityMultiplier = 1.2;
  double? _calculatedBmr;
  double? _calculatedTdee;

  @override
  void dispose() {
    _goalController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  void _setManualGoal() {
    final double? parsed = double.tryParse(_goalController.text.trim());
    if (parsed != null && parsed > 0) {
      setState(() {
        dailyGoal = parsed;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تم تحديد الهدف اليومي: ${dailyGoal.toStringAsFixed(0)} kcal',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _calculateBmrAndTdee() {
    final double? age = double.tryParse(_ageController.text.trim());
    final double? weight = double.tryParse(_weightController.text.trim());
    final double? height = double.tryParse(_heightController.text.trim());

    if (age == null ||
        weight == null ||
        height == null ||
        age <= 0 ||
        weight <= 0 ||
        height <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال العمر والوزن والطول بشكل صحيح'),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final double bmr = _isMale
        ? (10 * weight) + (6.25 * height) - (5 * age) + 5
        : (10 * weight) + (6.25 * height) - (5 * age) - 161;

    final double tdee = bmr * _activityMultiplier;

    setState(() {
      _calculatedBmr = bmr;
      _calculatedTdee = tdee;
    });
  }

  void _applyCalculatedGoal(double value) {
    setState(() {
      dailyGoal = value.roundToDouble();
      _goalController.text = dailyGoal.toStringAsFixed(0);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم اعتماد الهدف اليومي: ${dailyGoal.toStringAsFixed(0)} kcal',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double progress = dailyGoal > 0
        ? (calories / dailyGoal).clamp(0.0, 1.0)
        : 0.0;
    final double remaining = (dailyGoal - calories).clamp(0.0, dailyGoal);
    final Color cardBackgroundColor = Theme.of(context).colorScheme.surface;
    final Color primaryButtonColor = Theme.of(context).colorScheme.primary;
    final Color resetButtonColor = Theme.of(context)
        .colorScheme
        .surfaceContainerHighest;

    return Scaffold(
      body: SizedBox.expand(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF0F2027), Color(0xFF15262E), Color(0xFF0C1216)],
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.network(
                  'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?q=80&w=1600&auto=format&fit=crop',
                  fit: BoxFit.cover,
                  color: Colors.black.withValues(alpha: 0.65),
                  colorBlendMode: BlendMode.darken,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox.shrink();
                  },
                ),
              ),
              SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'بسم الله الرحمن الرحيم',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'برنامج التخسيس الشامل - تحكم بسعراتك',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 24),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: Card(
                            color: cardBackgroundColor.withValues(alpha: 0.93),
                            elevation: 12,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.accessibility_new,
                                    size: 52,
                                    color: primaryButtonColor,
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    '${calories.toStringAsFixed(0)} kcal',
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'المستهلك اليوم',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium,
                                  ),
                                  const SizedBox(height: 16),
                                  LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 10,
                                    backgroundColor: Colors.grey[800],
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      primaryButtonColor,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'الباقي من الهدف (${dailyGoal.toStringAsFixed(0)} kcal): ${remaining.toStringAsFixed(0)} kcal',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                  const SizedBox(height: 24),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 12,
                                    alignment: WrapAlignment.center,
                                    children: [
                                      _buildNumberButton(
                                        '+100',
                                        100,
                                        primaryButtonColor,
                                      ),
                                      _buildNumberButton(
                                        '+200',
                                        200,
                                        primaryButtonColor,
                                      ),
                                      _buildNumberButton(
                                        '+300',
                                        300,
                                        primaryButtonColor,
                                      ),
                                      _buildNumberButton(
                                        '+500',
                                        500,
                                        primaryButtonColor,
                                      ),
                                      _buildNumberButton(
                                        '+800',
                                        800,
                                        primaryButtonColor,
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: resetButtonColor,
                                          foregroundColor: Colors.white,
                                          minimumSize: const Size(105, 45),
                                        ),
                                        onPressed: () =>
                                            setState(() => calories = 0),
                                        child: const Text('تصفير'),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 28),
                                  const Divider(color: Colors.white24),
                                  const SizedBox(height: 16),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      'تحديد هدفك اليومي (kcal):',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(color: Colors.white),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _goalController,
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(
                                            labelText: 'اكتب هدف السعرات',
                                            border: OutlineInputBorder(),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: primaryButtonColor,
                                          foregroundColor: Colors.black,
                                          minimumSize: const Size(110, 52),
                                        ),
                                        onPressed: _setManualGoal,
                                        child: const Text('حفظ الهدف'),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    alignment: WrapAlignment.center,
                                    children: [
                                      _buildGoalPresetChip(1200),
                                      _buildGoalPresetChip(1500),
                                      _buildGoalPresetChip(1800),
                                      _buildGoalPresetChip(2200),
                                    ],
                                  ),
                                  const SizedBox(height: 28),
                                  const Divider(color: Colors.white24),
                                  const SizedBox(height: 16),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      'حساب احتياجك عبر BMR:',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(color: Colors.white),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      ChoiceChip(
                                        label: const Text('ذكر'),
                                        selected: _isMale,
                                        onSelected: (val) {
                                          if (val) {
                                            setState(() => _isMale = true);
                                          }
                                        },
                                      ),
                                      const SizedBox(width: 12),
                                      ChoiceChip(
                                        label: const Text('أنثى'),
                                        selected: !_isMale,
                                        onSelected: (val) {
                                          if (val) {
                                            setState(() => _isMale = false);
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _ageController,
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(
                                            labelText: 'العمر',
                                            border: OutlineInputBorder(),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextField(
                                          controller: _weightController,
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(
                                            labelText: 'الوزن (كغ)',
                                            border: OutlineInputBorder(),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextField(
                                          controller: _heightController,
                                          keyboardType: TextInputType.number,
                                          decoration: const InputDecoration(
                                            labelText: 'الطول (سم)',
                                            border: OutlineInputBorder(),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  DropdownButtonFormField<double>(
                                    initialValue: _activityMultiplier,
                                    decoration: const InputDecoration(
                                      labelText: 'مستوى النشاط اليومي',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 1.2,
                                        child: Text(
                                          'قليل الحركة / مكتبي (×1.2)',
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 1.375,
                                        child: Text('نشاط خفيف (×1.375)'),
                                      ),
                                      DropdownMenuItem(
                                        value: 1.55,
                                        child: Text('نشاط متوسط (×1.55)'),
                                      ),
                                      DropdownMenuItem(
                                        value: 1.725,
                                        child: Text(
                                          'نشاط عالٍ / رياضة مكثفة (×1.725)',
                                        ),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(
                                          () => _activityMultiplier = val,
                                        );
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryButtonColor,
                                      foregroundColor: Colors.black,
                                      minimumSize: const Size(
                                        double.infinity,
                                        46,
                                      ),
                                    ),
                                    onPressed: _calculateBmrAndTdee,
                                    child: const Text('احسب BMR والاحتياج'),
                                  ),
                                  if (_calculatedBmr != null &&
                                      _calculatedTdee != null) ...[
                                    const SizedBox(height: 16),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.35,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: Colors.white24,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Text(
                                            'معدل الأيض الأساسي (BMR): ${_calculatedBmr!.toStringAsFixed(0)} kcal',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'الاحتياج اليومي الكلي (TDEE): ${_calculatedTdee!.toStringAsFixed(0)} kcal',
                                            style: TextStyle(
                                              color: primaryButtonColor,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 8,
                                            alignment: WrapAlignment.center,
                                            children: [
                                              OutlinedButton(
                                                onPressed: () =>
                                                    _applyCalculatedGoal(
                                                      _calculatedTdee! - 400,
                                                    ),
                                                child: Text(
                                                  'خسارة وزن (${(_calculatedTdee! - 400).toStringAsFixed(0)})',
                                                ),
                                              ),
                                              OutlinedButton(
                                                onPressed: () =>
                                                    _applyCalculatedGoal(
                                                      _calculatedTdee!,
                                                    ),
                                                child: Text(
                                                  'ثبات الوزن (${_calculatedTdee!.toStringAsFixed(0)})',
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'ابدأ اليوم، غيّر حياتك',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoalPresetChip(double goalValue) {
    return ActionChip(
      label: Text('${goalValue.toStringAsFixed(0)} kcal'),
      onPressed: () => _applyCalculatedGoal(goalValue),
    );
  }

  Widget _buildNumberButton(String label, double amount, Color color) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.black,
        minimumSize: const Size(105, 45),
      ),
      onPressed: () => setState(() => calories += amount),
      child: Text(label),
    );
  }
}
