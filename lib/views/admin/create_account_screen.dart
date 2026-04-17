import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/routes.dart';
import '../../core/constants.dart';
import '../../core/session_manager.dart';
import '../../viewmodels/account_viewmodel.dart';
import '../../services/security_audit_service.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _emailController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _soldeController = TextEditingController();
  String _typeCompte = AppConstants.compteCourant;

  @override
  void dispose() {
    _nomController.dispose();
    _emailController.dispose();
    _telephoneController.dispose();
    _soldeController.dispose();
    super.dispose();
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _nomController.clear();
    _emailController.clear();
    _telephoneController.clear();
    _soldeController.clear();
    setState(() {
      _typeCompte = AppConstants.compteCourant;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF00327D),
        foregroundColor: Colors.white,
        title: const Text(
          'Créer un compte client',
          style: TextStyle(fontFamily: 'Manrope', fontWeight: FontWeight.w600),
        ),
        elevation: 0,
      ),
      body: Consumer<AccountViewModel>(
        builder: (context, accountVM, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 32),
                  _buildPersonalInfoSection(),
                  const SizedBox(height: 24),
                  _buildAccountConfigSection(),
                  const SizedBox(height: 24),
                  _buildSummaryCard(),
                  const SizedBox(height: 32),
                  _buildSubmitButton(accountVM),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF00327D).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'INTÉGRATION CLIENT',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFF00327D),
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Nouveau Client',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 32,
            fontWeight: FontWeight.w800,
            color: Color(0xFF191C1E),
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          AppTexts.newClientDesc,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            color: Color(0xFF434653),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalInfoSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F6),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.contact_page,
                  size: 18, color: Color(0xFF00327D)),
              const SizedBox(width: 8),
              Text(
                AppTexts.personalIdentity,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF434653),
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _nomController,
            decoration: _buildInputDecoration(
                AppTexts.labelFullName, AppTexts.hintName),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return AppTexts.validationRequired;
              }
              if (value.trim().length < 2) {
                return AppTexts.validationMinLength.replaceAll('{min}', '2');
              }
              return null;
            },
            autovalidateMode: AutovalidateMode.onUserInteraction,
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                return Column(
                  children: [
                    _buildEmailField(),
                    const SizedBox(height: 16),
                    _buildPhoneField(),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: _buildEmailField()),
                  const SizedBox(width: 16),
                  Expanded(child: _buildPhoneField()),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration:
          _buildInputDecoration(AppTexts.labelEmail, AppTexts.hintEmail),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return AppTexts.validationRequired;
        }
        final email = value.trim().toLowerCase();
        final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
        if (!emailRegex.hasMatch(email)) {
          return AppTexts.validationEmail;
        }
        return null;
      },
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: _telephoneController,
      keyboardType: TextInputType.phone,
      decoration:
          _buildInputDecoration(AppTexts.labelPhone, AppTexts.hintPhone),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return AppTexts.validationRequired;
        }
        final phone = value.trim();
        if (phone.length < 9) {
          return AppTexts.validationPhoneMin;
        }
        return null;
      },
      autovalidateMode: AutovalidateMode.onUserInteraction,
    );
  }

  Widget _buildAccountConfigSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F6),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance,
                  size: 18, color: Color(0xFF00327D)),
              const SizedBox(width: 8),
              const Text(
                'CONFIGURATION DU COMPTE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF434653),
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                return Column(
                  children: [
                    _buildAccountTypeField(),
                    const SizedBox(height: 16),
                    _buildInitialBalanceField(),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: _buildAccountTypeField()),
                  const SizedBox(width: 16),
                  Expanded(child: _buildInitialBalanceField()),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAccountTypeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppTexts.accountTypeLabel,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF434653),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFE6E8EA),
            borderRadius: BorderRadius.circular(16),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _typeCompte,
              isExpanded: true,
              icon: const Icon(Icons.expand_more, color: Color(0xFF434653)),
              items: AppConstants.accountTypeLabels.entries.map((entry) {
                return DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(entry.value),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _typeCompte = value!;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInitialBalanceField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppTexts.initialBalance,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF434653),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _soldeController,
          keyboardType: const TextInputType.numberWithOptions(
              decimal: true, signed: false),
          decoration: InputDecoration(
            hintText: '0',
            hintStyle: const TextStyle(color: Color(0xFF737784)),
            filled: true,
            fillColor: const Color(0xFFE6E8EA),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFF00327D), width: 2),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            suffixText: AppTexts.suffixCurrency,
            suffixStyle: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFF434653),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return AppTexts.validationRequired;
            }
            final amount = double.tryParse(value.trim());
            if (amount == null) {
              return AppTexts.validationNumber;
            }
            if (amount < 0) {
              return AppTexts.validationNegative;
            }
            final maxLimit = AppConstants.dailyLimits[_typeCompte] ??
                AppConstants.maxTransferAmountDaily;
            if (amount > maxLimit) {
              return AppTexts.validationMaxLimit
                  .replaceAll('{max}', maxLimit.toStringAsFixed(0));
            }
            return null;
          },
          autovalidateMode: AutovalidateMode.onUserInteraction,
        ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    final branch = AppConstants.defaultAgence;
    final tier = AppTexts.priorityPrivate;
    final currency = AppConstants.defaultCurrency;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF00327D), Color(0xFF0047AB)],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00327D).withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppTexts.summaryLabel,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white70,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 20),
          _buildSummaryRow(AppTexts.branchLabel, branch),
          const SizedBox(height: 12),
          _buildSummaryRow(AppTexts.tierLabel, tier),
          const SizedBox(height: 12),
          _buildSummaryRow(AppTexts.currencyLabel, currency),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  InputDecoration _buildInputDecoration(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF737784)),
      filled: true,
      fillColor: const Color(0xFFE6E8EA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF00327D), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    );
  }

  Widget _buildSubmitButton(AccountViewModel accountVM) {
    return Column(
      children: [
        Text(
          AppTexts.kycDisclaimer,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF434653),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00327D).withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: MaterialButton(
            onPressed: accountVM.isLoading ? null : _handleSubmit,
            padding: const EdgeInsets.symmetric(vertical: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: accountVM.isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text(
                    AppTexts.createAccount,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleSubmit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final confirmed = await _showConfirmationDialog();
    if (!confirmed || !mounted) return;

    final accountVM = context.read<AccountViewModel>();

    final email = _emailController.text.trim().toLowerCase();
    final telephone = _telephoneController.text.trim();
    final nom = _nomController.text.trim();
    final solde = double.parse(_soldeController.text.trim());

    final success = await accountVM.createClientAccount(
      nom: nom,
      email: email,
      telephone: telephone,
      typeCompte: _typeCompte,
      soldeInitial: solde,
    );

    if (!mounted) return;

    if (success) {
      final admin = UserSession();
      await SecurityAuditService().logAccountCreated(
        admin.userId,
        admin.userName,
        nom,
      );
      _clearForm();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppTexts.creationSuccess),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushReplacementNamed(context, AppRoutes.accountsList);
    } else {
      String errorMsg = accountVM.errorMessage ?? AppTexts.unknownError;
      if (errorMsg.contains('email-already-in-use')) {
        errorMsg = AppTexts.emailAlreadyInUse;
      } else if (errorMsg.contains('permission-denied')) {
        errorMsg = AppTexts.permissionDenied;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<bool> _showConfirmationDialog() async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: Text(
              AppTexts.confirmTitle,
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontWeight: FontWeight.w700,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppTexts.confirmCreatingAccount),
                const SizedBox(height: 8),
                Text(
                  _nomController.text.trim(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text('Email: ${_emailController.text.trim()}'),
                Text('Type: ${_typeCompte.toUpperCase()}'),
                Text('Solde: ${_soldeController.text.trim()} FCFA'),
                const SizedBox(height: 16),
                Text(
                  AppTexts.confirmMessage,
                  style: const TextStyle(
                    color: Color(0xFFBA1A1A),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(AppTexts.cancelButton),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00327D),
                  foregroundColor: Colors.white,
                ),
                child: Text(AppTexts.confirmButton),
              ),
            ],
          ),
        ) ??
        false;
  }
}
