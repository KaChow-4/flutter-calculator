import 'package:flutter/material.dart';
import 'package:expressions/expressions.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simple Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _expr = '';
  String _accumulator = '';
  String _result = '';
  bool _justEvaluated = false;

  static const int _maxLength = 200;

  final Set<String> _ops = const {'+', '-', '*', '/', '%'};

  bool _isOperator(String s) => _ops.contains(s);

  bool _isDigitChar(String s) => RegExp(r'^[0-9]$').hasMatch(s);

  String _formatDisplay(String expr) {
    final spaced = expr
        .replaceAllMapped(RegExp(r'([+\-*/()])'), (m) => ' ${m[1]} ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return spaced;
  }

  String? _lastChar() => _expr.isEmpty ? null : _expr[_expr.length - 1];

  bool _canAppend(String value) {
    if (_expr.length >= _maxLength) return false;
    return true;
  }

  void _onPressed(String value) {
    debugPrint('Button pressed: $value');
    setState(() {
      if (value == 'C') {
        _clearAll();
        return;
      }

      if (value == 'DEL') {
        _backspace();
        return;
      }

      if (value == '=') {
        _evaluate();
        return;
      }

      if (value == 'x²') {
        _handleSquare();
        return;
      }

      if (value == '√') {
        _handleSquareRoot();
        return;
      }

      if (_justEvaluated && (RegExp(r'[0-9.]').hasMatch(value) || value == '(')) {
        _expr = '';
        _result = '';
        _accumulator = '';
        _justEvaluated = false;
      } else if (_justEvaluated && _isOperator(value)) {
        _justEvaluated = false;
      }

      if (!_canAppend(value)) return;

      if (_isOperator(value)) {
        _handleOperator(value);
      } else if (value == '.') {
        _handleDot();
      } else if (value == '(') {
        _handleLeftParen();
      } else if (value == ')') {
        _handleRightParen();
      } else if (_isDigitChar(value)) {
        _handleDigit(value);
      }

      _accumulator = _formatDisplay(_expr);
      debugPrint('Expr after press: "$_expr" Acc: "$_accumulator"');
    });
  }

  void _clearAll() {
    _expr = '';
    _accumulator = '';
    _result = '';
    _justEvaluated = false;
  }

  void _backspace() {
    if (_expr.isEmpty) return;
    _expr = _expr.substring(0, _expr.length - 1);
    _accumulator = _formatDisplay(_expr);
    _result = '';
    _justEvaluated = false;
  }

  void _handleSquare() {
    if (_expr.isEmpty) return;
    final lc = _lastChar()!;
    if (lc == '(' || _isOperator(lc) || lc == '.') return;
    _expr = '($_expr)^2';
    _accumulator = _formatDisplay(_expr);
  }

  void _handleSquareRoot() {
    if (_expr.isEmpty) return;
    final lc = _lastChar()!;
    if (lc == '(' || _isOperator(lc) || lc == '.') return;
    _expr = 'sqrt($_expr)';
    _accumulator = _formatDisplay(_expr);
  }

  void _handleOperator(String op) {
    if (_expr.isEmpty) {
      if (op == '-') {
        _expr = '-';
      }
      return;
    }

    final lc = _lastChar()!;
    if (_isOperator(lc)) {
      _expr = _expr.substring(0, _expr.length - 1) + op;
      return;
    }

    if (lc == '(') {
      if (op == '-') {
        _expr += '-';
      }
      return;
    }

    if (lc == '.') {
      return;
    }

    _expr += op;
  }

  void _handleDot() {
    if (_expr.isEmpty) {
      _expr = '0.';
      return;
    }

    final lc = _lastChar()!;
    if (lc == '(' || lc == ')') return;

    final numStart = _findCurrentNumberStart();
    final current = _expr.substring(numStart);
    if (current.contains('.')) return;

    if (_isOperator(lc) || lc == '(') {
      _expr += '0.';
    } else if (_isDigitChar(lc)) {
      _expr += '.';
    }
  }

  void _handleDigit(String d) {
    if (_expr.isEmpty) {
      _expr = d;
      return;
    }
    final lc = _lastChar()!;
    if (lc == ')') {
      return;
    }
    _expr += d;
  }

  void _handleLeftParen() {
    if (_expr.isEmpty) {
      _expr += '(';
      return;
    }
    final lc = _lastChar()!;
    if (_isOperator(lc) || lc == '(') {
      _expr += '(';
    }
  }

  void _handleRightParen() {
    if (_expr.isEmpty) return;
    final lc = _lastChar()!;
    if (!_isDigitChar(lc) && lc != ')') return;

    final opens = '('.allMatches(_expr).length;
    final closes = ')'.allMatches(_expr).length;
    if (opens > closes) {
      _expr += ')';
    }
  }

  int _findCurrentNumberStart() {
    int i = _expr.length - 1;
    while (i >= 0 && RegExp(r'[0-9.]').hasMatch(_expr[i])) {
      i--;
    }
    return i + 1;
  }

  void _evaluate() {
    if (_expr.isEmpty) return;

    final lc = _lastChar();
    if (lc != null && (_isOperator(lc) || lc == '(' || lc == '.')) {
      return;
    }

    final opens = '('.allMatches(_expr).length;
    final closes = ')'.allMatches(_expr).length;
    if (opens != closes) {
      _result = 'Error';
      _accumulator = '${_formatDisplay(_expr)} = Error';
      _justEvaluated = true;
      return;
    }

    try {
      // Handle custom operations: sqrt and ^2
      String processedExpr = _expr;
      
      // Replace sqrt(x) with sqrt function calls
      final sqrtRegex = RegExp(r'sqrt\(([^)]+)\)');
      processedExpr = processedExpr.replaceAllMapped(sqrtRegex, (match) {
        final innerExpr = match.group(1)!;
        return '(($innerExpr)^0.5)';
      });
      
      // Replace x^2 with x*x
      processedExpr = processedExpr.replaceAll('^2', '*')
          .replaceAllMapped(RegExp(r'\(([^)]+)\)\*'), (m) {
        final expr = m.group(1)!;
        return '(($expr)*($expr))';
      });
      
      final expression = Expression.parse(processedExpr);
      final evaluator = const ExpressionEvaluator();
      final dynamic evalResult = evaluator.eval(expression, {});

      num? asNum;
      if (evalResult is int) {
        asNum = evalResult;
      } else if (evalResult is double) {
        asNum = evalResult;
      } else if (evalResult is num) {
        asNum = evalResult;
      }

      if (asNum == null) {
        _result = evalResult.toString();
        _accumulator = '${_formatDisplay(_expr)} = $_result';
      } else {
        if (asNum.isInfinite || asNum.isNaN) {
          _result = 'Error';
          _accumulator = '${_formatDisplay(_expr)} = Error';
        } else if (asNum == asNum.roundToDouble()) {
          _result = asNum.toInt().toString();
          _accumulator = '${_formatDisplay(_expr)} = $_result';
        } else {
          _result = asNum.toString();
          _accumulator = '${_formatDisplay(_expr)} = $_result';
        }
      }

      _expr = (_result == 'Error') ? _expr : _result;
      _justEvaluated = true;
    } catch (e) {
      _result = 'Error';
      _accumulator = '${_formatDisplay(_expr)} = Error';
      _justEvaluated = true;
    }
  }

  Widget _buildButton(
    String label, {
    Color? bgColor,
    Color? fgColor,
    double fontSize = 24,
  }) {
    return Padding(
      padding: const EdgeInsets.all(6.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor ?? Colors.grey[200],
          foregroundColor: fgColor ?? Colors.black,
          padding: const EdgeInsets.all(18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () => _onPressed(label),
        child: Text(
          label,
          style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final opBg = Colors.orange[100];
    final opFg = Colors.black;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculator'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                color: Colors.indigo[50],
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Text(
                        _accumulator.isEmpty ? '0' : _accumulator,
                        style: const TextStyle(fontSize: 20, color: Colors.black87),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _result.isEmpty ? '' : _result,
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _buildButton('7')),
                        Expanded(child: _buildButton('8')),
                        Expanded(child: _buildButton('9')),
                        Expanded(child: _buildButton('/', bgColor: opBg, fgColor: opFg)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: _buildButton('4')),
                        Expanded(child: _buildButton('5')),
                        Expanded(child: _buildButton('6')),
                        Expanded(child: _buildButton('*', bgColor: opBg, fgColor: opFg)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: _buildButton('1')),
                        Expanded(child: _buildButton('2')),
                        Expanded(child: _buildButton('3')),
                        Expanded(child: _buildButton('-', bgColor: opBg, fgColor: opFg)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: _buildButton('0')),
                        Expanded(child: _buildButton('.')),
                        Expanded(child: _buildButton('=', bgColor: Colors.blueAccent, fgColor: Colors.white)),
                        Expanded(child: _buildButton('+', bgColor: opBg, fgColor: opFg)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: _buildButton('C', bgColor: Colors.red[200], fgColor: Colors.black)),
                        Expanded(child: _buildButton('DEL', bgColor: Colors.red[100], fgColor: Colors.black)),
                        Expanded(child: _buildButton('√', bgColor: Colors.deepPurple[100], fgColor: Colors.black)),
                        Expanded(child: _buildButton('x²', bgColor: Colors.deepPurple[100], fgColor: Colors.black)),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(child: _buildButton('(', bgColor: Colors.indigo[100], fgColor: Colors.black)),
                        Expanded(child: _buildButton(')', bgColor: Colors.indigo[100], fgColor: Colors.black)),
                        Expanded(child: _buildButton('%', bgColor: opBg, fgColor: opFg)),
                        Expanded(flex: 0, child: SizedBox.shrink()),
                      ],
                    ),
                  ]
                      .map(
                        (w) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: w,
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

