import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final Color seed = const Color(0xFF5B2BEA);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String displayValue = '0';
  double? firstOperand;
  String? selectedOperator;
  bool isFreshEntry = true;

  void onNumberPress(String digit) {
    setState(() {
      if (isFreshEntry || displayValue == '0') {
        displayValue = digit;
        isFreshEntry = false;
      } else {
        displayValue += digit;
      }
    });
  }

  void onDecimalPoint() {
    setState(() {
      if (isFreshEntry) {
        displayValue = '0.';
        isFreshEntry = false;
        return;
      }
      if (!displayValue.contains('.')) {
        displayValue += '.';
      }
    });
  }

  void onOperatorPress(String operatorSymbol) {
    setState(() {
      firstOperand = double.tryParse(displayValue) ?? 0.0;
      selectedOperator = operatorSymbol;
      isFreshEntry = true;
    });
  }

  void onClear() {
    setState(() {
      displayValue = '0';
      firstOperand = null;
      selectedOperator = null;
      isFreshEntry = true;
    });
  }

  void onDelete() {
    setState(() {
      if (isFreshEntry) return;
      if (displayValue.length <= 1) {
        displayValue = '0';
        isFreshEntry = true;
      } else {
        displayValue = displayValue.substring(0, displayValue.length - 1);
      }
    });
  }

  void onEquals() {
    final double? secondOperand = double.tryParse(displayValue);
    if (firstOperand == null || secondOperand == null || selectedOperator == null) {
      return;
    }

    double result;
    switch (selectedOperator) {
      case '+':
        result = firstOperand! + secondOperand;
        break;
      case '-':
        result = firstOperand! - secondOperand;
        break;
      case '*':
        result = firstOperand! * secondOperand;
        break;
      case '/':
        if (secondOperand == 0) {
          setState(() {
            displayValue = 'Error';
            isFreshEntry = true;
          });
          return;
        }
        result = firstOperand! / secondOperand;
        break;
      default:
        return;
    }

    setState(() {
      displayValue = _formatNumber(result);
      firstOperand = null;
      selectedOperator = null;
      isFreshEntry = true;
    });
  }

  String _formatNumber(double value) {
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    String asString = value.toStringAsFixed(10);
    asString = asString.replaceFirst(RegExp(r"\.0+$"), '');
    asString = asString.replaceFirst(RegExp(r"(\.\d*?[1-9])0+$"), r"$1");
    return asString;
  }

  void onToggleSign() {
    if (displayValue == '0' || displayValue == 'Error' || isFreshEntry) {
      return;
    }
    setState(() {
      if (displayValue.startsWith('-')) {
        displayValue = displayValue.substring(1);
      } else {
        displayValue = '-$displayValue';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1F1147), Color(0xFF2E1270), Color(0xFF170C34)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Calculator',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: colors.onPrimary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _buildDisplayCard(colors),
                const SizedBox(height: 16),
                Expanded(child: _buildKeypad(colors)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDisplayCard(ColorScheme colors) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66110A28),
            blurRadius: 24,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          displayValue,
          key: const ValueKey('display'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 56,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad(ColorScheme colors) {
    const double spacing = 12;
    Widget row(List<_CalcButtonData> items) {
      return Expanded(
        child: Row(
          children: [
            for (int i = 0; i < items.length; i++) ...[
              Expanded(
                flex: items[i].flex,
                child: _CalculatorButton(
                  label: items[i].label,
                  variant: items[i].variant,
                  onTap: items[i].onTap,
                ),
              ),
              if (i != items.length - 1) const SizedBox(width: spacing),
            ]
          ],
        ),
      );
    }

    return Column(
      children: [
        row([
          _CalcButtonData(label: 'AC', variant: _BtnVariant.secondary, onTap: onClear),
          _CalcButtonData(label: '⌫', variant: _BtnVariant.secondary, onTap: onDelete),
          _CalcButtonData(label: '±', variant: _BtnVariant.secondary, onTap: onToggleSign),
          _CalcButtonData(label: '/', variant: _BtnVariant.accent, onTap: () => onOperatorPress('/')),
        ]),
        const SizedBox(height: spacing),
        row([
          _CalcButtonData(label: '7', onTap: () => onNumberPress('7')),
          _CalcButtonData(label: '8', onTap: () => onNumberPress('8')),
          _CalcButtonData(label: '9', onTap: () => onNumberPress('9')),
          _CalcButtonData(label: '*', variant: _BtnVariant.accent, onTap: () => onOperatorPress('*')),
        ]),
        const SizedBox(height: spacing),
        row([
          _CalcButtonData(label: '4', onTap: () => onNumberPress('4')),
          _CalcButtonData(label: '5', onTap: () => onNumberPress('5')),
          _CalcButtonData(label: '6', onTap: () => onNumberPress('6')),
          _CalcButtonData(label: '-', variant: _BtnVariant.accent, onTap: () => onOperatorPress('-')),
        ]),
        const SizedBox(height: spacing),
        row([
          _CalcButtonData(label: '1', onTap: () => onNumberPress('1')),
          _CalcButtonData(label: '2', onTap: () => onNumberPress('2')),
          _CalcButtonData(label: '3', onTap: () => onNumberPress('3')),
          _CalcButtonData(label: '+', variant: _BtnVariant.accent, onTap: () => onOperatorPress('+')),
        ]),
        const SizedBox(height: spacing),
        row([
          _CalcButtonData(label: '0', flex: 2, onTap: () => onNumberPress('0')),
          _CalcButtonData(label: '.', onTap: onDecimalPoint),
          _CalcButtonData(label: '=', variant: _BtnVariant.primary, onTap: onEquals),
        ]),
      ],
    );
  }
}

enum _BtnVariant { primary, secondary, accent, normal }

class _CalcButtonData {
  _CalcButtonData({
    required this.label,
    required this.onTap,
    this.variant = _BtnVariant.normal,
    this.isExpanded = false,
    this.flex = 1,
  });

  final String label;
  final VoidCallback onTap;
  final _BtnVariant variant;
  final bool isExpanded;
  final int flex;
}

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({
    required this.label,
    required this.onTap,
    this.variant = _BtnVariant.normal,
  });

  final String label;
  final VoidCallback onTap;
  final _BtnVariant variant;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isTextOperator = ['+', '-', '*', '/', '='].contains(label);
    Color background;
    Color foreground;

    switch (variant) {
      case _BtnVariant.primary:
        background = colors.primary;
        foreground = colors.onPrimary;
        break;
      case _BtnVariant.secondary:
        background = colors.surfaceVariant.withOpacity(0.35);
        foreground = colors.onSurface;
        break;
      case _BtnVariant.accent:
        background = colors.secondaryContainer;
        foreground = colors.onSecondaryContainer;
        break;
      case _BtnVariant.normal:
      default:
        background = Colors.white.withOpacity(0.10);
        foreground = colors.onSurface;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isTextOperator ? 28 : 24,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
