import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'BankFlow';
  static const String defaultCurrency = 'XOF';
  static const String defaultAgence = 'Dakar Main Hub';

  static const Color primaryColor = Color(0xFF00327D);
  static const Color secondaryColor = Color(0xFF0047AB);
  static const Color accentColor = Color(0xFF007AFF);
  static const Color successColor = Color(0xFF166534);
  static const Color warningColor = Color(0xFF92400E);
  static const Color errorColor = Color(0xFFBA1A1A);

  static const double defaultTransferFee = 500.0;
  static const double premiumTransferFee = 250.0;
  static const double vipTransferFee = 0.0;

  static const int minPasswordLength = 6;
  static const int maxTransactionHistory = 50;

  static const String roleClient = 'client';
  static const String roleAdmin = 'admin';

  static const String statusActif = 'actif';
  static const String statusInactif = 'inactif';
  static const String statusPending = 'pending';

  static const String compteCourant = 'courant';
  static const String compteEpargne = 'epargne';
  static const String compteVip = 'vip';

  static const double maxTransferAmountDaily = 10000000.0;
  static const double maxTransferAmountSingle = 5000000.0;

  static const int minAccountNumberLength = 10;
  static const int maxAccountNumberLength = 20;

  static const String firebaseCollectionUsers = 'users';
  static const String firebaseCollectionAccounts = 'accounts';
  static const String firebaseCollectionTransactions = 'transactions';

  static const Map<String, double> transferLimits = {
    'courant': 5000000.0,
    'epargne': 10000000.0,
    'vip': 50000000.0,
  };

  static const Map<String, double> dailyLimits = {
    'courant': 10000000.0,
    'epargne': 20000000.0,
    'vip': 100000000.0,
  };

  static const Map<String, String> accountTypeLabels = {
    'courant': 'Compte Courant',
    'epargne': 'Compte d\'Épargne',
    'vip': 'Compte VIP',
  };
}

class AppTexts {
  static const String appTitle = 'BankFlow';
  static const String welcome = 'Bienvenue';
  static const String login = 'Connexion';
  static const String logout = 'Déconnexion';
  static const String signUp = 'S\'inscrire';
  static const String forgotPassword = 'Mot de passe oublié?';

  static const String transfer = 'Transfert';
  static const String history = 'Historique';
  static const String dashboard = 'Tableau de bord';
  static const String notifications = 'Notifications';
  static const String profile = 'Profil';
  static const String settings = 'Paramètres';

  static const String amount = 'Montant';
  static const String recipient = 'Bénéficiaire';
  static const String description = 'Description';
  static const String send = 'Envoyer';
  static const String confirm = 'Confirmer';
  static const String cancel = 'Annuler';

  static const String errorNetwork = 'Erreur de connexion';
  static const String errorServer = 'Erreur serveur';
  static const String errorUnknown = 'Erreur inconnue';
  static const String retry = 'Réessayer';

  static const String noAccounts = 'Aucun compte';
  static const String noTransactions = 'Aucune transaction';
  static const String loading = 'Chargement...';

  static const String adminDashboard = 'Tableau de bord Admin';
  static const String accountManagement = 'Gestion des comptes';
  static const String createAccount = 'Créer un compte';
  static const String allAccounts = 'Tous les comptes';

  static const String statusActive = 'Actif';
  static const String statusInactive = 'Inactif';
  static const String statusPending = 'En attente';

  static const String fee = 'Frais';
  static const String total = 'Total';
  static const String balance = 'Solde';

  static const String createAccountTitle = 'Créer un compte client';
  static const String clientOnboarding = 'INTÉGRATION CLIENT';
  static const String newClient = 'Nouveau Client';
  static const String newClientDesc =
      'Créez un nouveau compte bancaire pour un client dans l\'écosystème BankFlow.';
  static const String personalIdentity = 'IDENTITÉ DU CLIENT';
  static const String accountConfiguration = 'CONFIGURATION DU COMPTE';
  static const String accountTypeLabel = 'Type de compte';
  static const String initialBalance = 'Solde initial (FCFA)';
  static const String summaryLabel = 'RÉCAPITULATIF';
  static const String branchLabel = 'Agence';
  static const String tierLabel = 'Niveau';
  static const String currencyLabel = 'Devise';
  static const String priorityPrivate = 'Priority Private';

  static const String validationRequired = 'Ce champ est obligatoire';
  static const String validationMinLength =
      'Doit contenir au moins 2 caractères';
  static const String validationEmail = 'Email invalide';
  static const String validationPhone = 'Numéro trop court';
  static const String validationPhoneMin = 'Numéro trop court';
  static const String validationNumber = 'Montant invalide';
  static const String validationNegative = 'Ne peut être négatif';
  static const String validationMaxLimit = 'Solde maximum: {max} FCFA';

  static const String confirmTitle = 'Confirmer la création';
  static const String confirmButton = 'Confirmer';
  static const String cancelButton = 'Annuler';
  static const String confirmMessage = 'Cette action ne peut pas être annulée.';
  static const String confirmCreatingAccount = 'Créer un compte pour :';

  static const String creationSuccess = 'Compte créé avec succès!';
  static const String creationError = 'Erreur lors de la création du compte';
  static const String unknownError = 'Erreur inconnue';
  static const String emailAlreadyInUse =
      'Cet email est déjà utilisé par un compte existant.';
  static const String permissionDenied =
      'Permission refusée. Vérifiez les règles Firebase.';

  static const String labelFullName = 'Nom complet';
  static const String hintName = 'Jean Dupont';
  static const String labelEmail = 'Email';
  static const String hintEmail = 'client@exemple.com';
  static const String labelPhone = 'Téléphone';
  static const String hintPhone = '+221 77 000 00 00';
  static const String suffixCurrency = 'FCFA';
  static const String kycDisclaimer =
      'En poursuivant, vous confirmez que tous les documents KYC ont été vérifiés et que le client respecte les exigences de capital minimum.';
}
