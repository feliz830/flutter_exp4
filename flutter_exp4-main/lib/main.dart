import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EMI Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.purple,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const EmiCalculator(),
    );
  }
}

class EmiCalculator extends StatefulWidget {
  const EmiCalculator({super.key});

  @override
  State<EmiCalculator> createState() => _EmiCalculatorState();
}

class _EmiCalculatorState extends State<EmiCalculator> {
  // Global key for the form
  final _formKey = GlobalKey<FormState>();

  // Controllers to get text from the input fields
  final _loanAmountController = TextEditingController();
  final _annualRateController = TextEditingController();
  final _tenureController = TextEditingController();

  // State variables to hold the results
  String _emiResult = '';
  String _totalInterestResult = '';

  @override
  void dispose() {
    _loanAmountController.dispose();
    _annualRateController.dispose();
    _tenureController.dispose();
    super.dispose();
  }

  // This function performs the EMI calculation
  void _calculateEmi() {
    if (_formKey.currentState!.validate()) {
      final double? loanAmount = double.tryParse(_loanAmountController.text);
      final double? annualRate = double.tryParse(_annualRateController.text);
      final int? tenureInMonths = int.tryParse(_tenureController.text);

      // Validate that all inputs are valid numbers and are positive
      if (loanAmount != null && loanAmount > 0 && annualRate != null && annualRate > 0 && tenureInMonths != null && tenureInMonths > 0) {
        // EMI Formula
        final double monthlyRate = annualRate / 12 / 100;
        final double emi = loanAmount * monthlyRate * (pow(1 + monthlyRate, tenureInMonths) / (pow(1 + monthlyRate, tenureInMonths) - 1));
        final double totalPayable = emi * tenureInMonths;
        final double totalInterest = totalPayable - loanAmount;

        setState(() {
          _emiResult = 'Monthly EMI: ₹${emi.toStringAsFixed(2)}';
          _totalInterestResult = 'Total Interest: ₹${totalInterest.toStringAsFixed(2)}';
        });
      } else {
        setState(() {
          _emiResult = 'Please enter valid positive numbers in all fields.';
          _totalInterestResult = '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EMI Calculator', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.purple.shade600,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Loan Amount input field
              TextFormField(
                controller: _loanAmountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Loan Amount (P)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  prefixText: '₹',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the loan amount';
                  }
                  if (double.tryParse(value) == null || double.tryParse(value)! <= 0) {
                    return 'Please enter a valid positive number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Annual Interest Rate input field
              TextFormField(
                controller: _annualRateController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Annual Interest Rate (%) (R)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  suffixText: '%',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the interest rate';
                  }
                  if (double.tryParse(value) == null || double.tryParse(value)! <= 0) {
                    return 'Please enter a valid positive number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Loan Tenure input field
              TextFormField(
                controller: _tenureController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Loan Tenure (in months) (N)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the loan tenure';
                  }
                  if (int.tryParse(value) == null || int.tryParse(value)! <= 0) {
                    return 'Please enter a valid positive integer';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // "Calculate EMI" button
              ElevatedButton(
                onPressed: _calculateEmi,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Calculate EMI', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(height: 30),

              // Display the results
              if (_emiResult.isNotEmpty)
                Column(
                  children: [
                    Text(
                      'Loan Amount: ₹${_loanAmountController.text}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _emiResult,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _totalInterestResult,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
