import 'package:calculator/enum/operation.type.dart';
import 'package:calculator/pages/historic.page.dart';
import 'package:calculator/widgets/button.widget.dart';
import 'package:flutter/material.dart';

class CalculatorPage extends StatefulWidget {
  final VoidCallback? onThemeToggle;
  final bool isDarkMode;

  const CalculatorPage({
    super.key,
    this.onThemeToggle,
    this.isDarkMode = false,
  });

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  late String displayNumber;
  OperationTypeEnum? operationtype;
  final List<String> _history = [];
  @override

    void initState() {
      displayNumber = '0';
      super.initState();
    }

    // helper methods for validation and messages
    bool _lastCharIsOperator() {
      if (displayNumber.isEmpty) return false;
      final last = displayNumber.characters.last;
      return _isOperator(last);
    }

    bool _isOperator(String c) {
      return OperationTypeEnum.values.any((op) => op.symbol == c);
    }

    void _showError(String message) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }

    void setOperationType(OperationTypeEnum newtype) {
      if (_lastCharIsOperator() || displayNumber.isEmpty) {
        _showError('Operação inválida');
        return;
      }
      setState(() {
        operationtype = newtype;
        displayNumber += newtype.symbol;
      });
    }

    void clearDisplay() {
      setState(() {
        displayNumber = '0';
        operationtype = null;
      });
    }

    void appendNumber(String stringNumber) {
      // block multiple commas in same number and comma immediately after operator
      if (stringNumber == ',') {
        final lastNumber = displayNumber.split(RegExp(r'[\+\-x÷]')).last;
        if (lastNumber.isEmpty) {
          // cannot start a number with comma (e.g. after '+')
          _showError('Formato inválido');
          return;
        }
        if (lastNumber.contains(',')) {
          _showError('Número já contém vírgula');
          return;
        }
      }

      setState(() {
        if (displayNumber == '0' && stringNumber != ',') {
          displayNumber = stringNumber;
        } else {
          displayNumber += stringNumber;
        }
      });
    }

    void clearLastEntry() {
      setState(() {
        if (displayNumber.length > 1) {
          displayNumber = displayNumber.substring(0, displayNumber.length - 1);
        } else {
          displayNumber = '0';
        }
      });
    }

    void applyPercentage() {
      if (_lastCharIsOperator()) {
        _showError('Operação inválida');
        return;
      }

      final numberReg = RegExp(r'([0-9]+[\.,]?[0-9]*)');
      final matches = numberReg.allMatches(displayNumber).toList();
      if (matches.isEmpty) return;

      final operators = getOperators(displayNumber);
      final lastMatch = matches.last;
      double currentValue =
          double.parse(lastMatch.group(1)!.replaceAll(',', '.'));

      double result;

      if (operators.isNotEmpty) {
        double baseValue =
            double.parse(matches.first.group(1)!.replaceAll(',', '.'));

        OperationTypeEnum lastOperator = operators.last;

        if (lastOperator == OperationTypeEnum.addition ||
            lastOperator == OperationTypeEnum.subtraction) {
          result = baseValue * (currentValue / 100);
        } else {
          result = currentValue / 100;
        }
      } else {
        result = currentValue / 100;
      }

      String formatted = result
          .toString()
          .replaceAll(RegExp(r'\.?0+$'), '')
          .replaceAll('.', ',');

      setState(() {
        displayNumber =
            displayNumber.replaceRange(lastMatch.start, lastMatch.end, formatted);
      });
    }

    List<double> parseNumbers(String expression) {
      RegExp regExp = RegExp(r'[0-9.]+\.?[0-9]*');
      var matches = regExp.allMatches(expression);
      List<double> numbers = [];
      for (var match in matches) {
        String numberText = match.group(0)!;
        numbers.add(double.parse(numberText));
      }
      return numbers;
    }

    List<OperationTypeEnum> getOperators(String expression) {
      final expression1 = expression.characters
          .where((x) => OperationTypeEnum.values.any((op) => op.symbol == x));
      return expression1
          .map((x) => OperationTypeEnum.values
              .firstWhere((op) => op.symbol == x))
          .toList();
    }

    void resolvePriorityOperations(
      List<double> numbers,
      List<OperationTypeEnum> operators,
    ) {
      int index = 0;
      while (index < operators.length) {
        if (operators[index] == OperationTypeEnum.multiplication) {
          numbers[index] = numbers[index] * numbers[index + 1];
          numbers.removeAt(index + 1);
          operators.removeAt(index);
        } else if (operators[index] == OperationTypeEnum.division) {
          numbers[index] = numbers[index] / numbers[index + 1];
          numbers.removeAt(index + 1);
          operators.removeAt(index);
        } else {
          index++;
        }
      }
    }

    double resolveAdditionAndSubtraction(
      List<double> numbers,
      List<OperationTypeEnum> operators,
    ) {
      int index = 0;
      while (index < operators.length) {
        if (operators[index] == OperationTypeEnum.addition) {
          numbers[index] = numbers[index] + numbers[index + 1];
          numbers.removeAt(index + 1);
          operators.removeAt(index);
        } else {
          numbers[index] = numbers[index] - numbers[index + 1];
          numbers.removeAt(index + 1);
          operators.removeAt(index);
        }
        index++;
      }
      return numbers[0];
    }

    void calculateResult() {
      if (_lastCharIsOperator()) {
        _showError('Expressão incompleta');
        return;
      }
      String expression = displayNumber.replaceAll(',', '.');
      List<double> numbers = parseNumbers(expression);
      List<OperationTypeEnum> operations = getOperators(expression);
      for (int i = 0; i < operations.length; i++) {
        if (operations[i] == OperationTypeEnum.division &&
            numbers.length > i + 1 &&
            numbers[i + 1] == 0) {
          _showError('Divisão por zero');
          return;
        }
      }
      resolvePriorityOperations(numbers, operations);
      final result = resolveAdditionAndSubtraction(numbers, operations);

      String formattedResult;
      if (result % 1 == 0) {
        formattedResult = result.toInt().toString();
      } else {
        String s = result.toString();
        if (s.contains('.')) {
          s = s.replaceAll(RegExp(r'0+\$'), '');
          if (s.endsWith('.')) s = s.substring(0, s.length - 1);
        }
        formattedResult = s.replaceAll('.', ',');
      }

      final entry = '$displayNumber = $formattedResult';
      _history.add(entry);

      setState(() {
        displayNumber = formattedResult;
      });
    }
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode
                ? Icons.light_mode
                : Icons.dark_mode),
            onPressed: widget.onThemeToggle,
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HistoricPage(
                    history: _history,
                    onClear: () {
                      setState(() {
                        _history.clear();
                      });
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          /// HISTÓRICO FIXO 200px
          SizedBox(
            height: 200,
            width: double.infinity,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey[400]!,
                  ),
                ),
              ),
              child: SingleChildScrollView(
                reverse: true,
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.end,
                  children: _history.isEmpty
                      ? [
                          Text(
                            "Sem histórico",
                            style: TextStyle(
                              color: Colors.grey[400],
                            ),
                          )
                        ]
                      : (_history.length > 4
                      ? _history.sublist(_history.length - 4)
                      : _history)
                      .map(
                        (e) {
                          final parts = e.split('=');

                          final expression = parts[0].trim();
                          final result = parts.length > 1 ? parts[1].trim() : '';

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  expression,
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  '= $result',
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 20,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      )
                      .toList(),
                ),
              ),
            ),
          ),

          /// DISPLAY
          Container(
            height: 70,
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(
                    horizontal: 16),
            alignment:
                Alignment.centerRight,
            color: Colors.black12,
            child: Text(
              displayNumber,
              style: const TextStyle(
                fontSize: 48,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 10),
            // Botões posicionados embaixo
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Row(children: [
                  ButtonWidget( 
                    text: 'AC', 
                    onPressed: () {
                      clearDisplay();
                    }, 
                    color: Colors.red
                  ),
                  ButtonWidget(
                    text: "\u232B", 
                    onPressed: () {
                      clearLastEntry();
                  }, 
                  color: Colors.grey[500],
                  textColor: Colors.white,
                ),
                ButtonWidget(
                    text: "%", 
                    onPressed: () {
                    applyPercentage();
                  }, 
                  color: Colors.blue,
                  textColor: Colors.white,
                ),
                ButtonWidget(
                  text: '÷', 
                  onPressed: () {
                    setOperationType(OperationTypeEnum.division);
                  }, color: Colors.blue, 
                  textColor: Colors.white,
                ),
                ]),
                Row(children: [
                  ButtonWidget(
                    text: '7', 
                    onPressed: () {
                      appendNumber('7');
                    }),
                  ButtonWidget(
                    text: '8', 
                    onPressed: () {
                        appendNumber('8');
                  }),
                  ButtonWidget( 
                    text: '9', 
                    onPressed: () {
                        appendNumber('9');
                  }),
                  ButtonWidget( 
                    text: 'x', 
                    onPressed: () {
                      setOperationType(OperationTypeEnum.multiplication);
                    }, 
                    color: Colors.blue, 
                    textColor: Colors.white,
                  ),
                ]),
                Row(children: [
                  ButtonWidget(
                    text: '4', 
                    onPressed: () {
                        appendNumber('4');
                    }),
                  ButtonWidget(
                    text: '5', 
                    onPressed: () {
                        appendNumber('5');
                  }),
                  ButtonWidget( 
                    text: '6', 
                    onPressed: () {
                        appendNumber('6');
                  }),
                  ButtonWidget( 
                    text: '-', 
                    onPressed: () {
                      setOperationType(OperationTypeEnum.subtraction);
                    }, 
                    color: Colors.blue, 
                    textColor: Colors.white,
                  ),
                ]),
                Row(children: [
                  ButtonWidget(
                    text: '1', 
                    onPressed: () {
                        appendNumber('1');
                    }),
                  ButtonWidget(
                    text: '2', 
                    onPressed: () {
                        appendNumber('2');
                  }),
                  ButtonWidget( 
                    text: '3', 
                    onPressed: () {
                        appendNumber('3');
                  }),
                  ButtonWidget( 
                    text: '+', 
                    onPressed: () {
                      setOperationType(OperationTypeEnum.addition);
                    }, 
                    color: Colors.blue, 
                    textColor: Colors.white,
                  ),
                ]),
                Row(children: [
                  ButtonWidget(
                    text: '0', 
                    onPressed: () {
                        appendNumber('0');
                    }),
                  ButtonWidget(
                    text: ',', 
                    onPressed: () {
                      appendNumber(',');
                  }),
                  ButtonWidget( 
                    text: '=', 
                    onPressed: () {
                        calculateResult();
                  },
                  color: Colors.green, 
                  textColor: Colors.white,
                ),
                ]),
                  ],
                ),
            ),
          ),
        ],
      ),
    );
  }
}