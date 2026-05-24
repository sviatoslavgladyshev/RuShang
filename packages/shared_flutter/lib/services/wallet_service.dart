import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expandly/dev_preview.dart';
import 'package:expandly/services/firebase_backend_service.dart';

class WalletSummary {
  const WalletSummary({
    required this.balance,
    required this.currency,
  });

  final double balance;
  final String currency;
}

class PaymentRequest {
  const PaymentRequest({
    required this.id,
    required this.amount,
    required this.currency,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.requestedBy,
  });

  final String id;
  final double amount;
  final String currency;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? requestedBy;

  factory PaymentRequest.fromMap(Map<String, dynamic> map, String id) {
    return PaymentRequest(
      id: id,
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      currency: map['currency'] as String? ?? 'CNY',
      status: map['status'] as String? ?? PaymentRequestStatus.pending,
      createdAt: FirebaseBackendService.parseTimestamp(map['createdAt']),
      updatedAt: FirebaseBackendService.parseTimestamp(map['updatedAt']),
      requestedBy: map['requestedBy'] as String?,
    );
  }
}

class PaymentRequestStatus {
  const PaymentRequestStatus._();

  static const pending = 'pending';
  static const approved = 'approved';
  static const rejected = 'rejected';
}

class WalletService {
  const WalletService._();

  static DocumentReference<Map<String, dynamic>> _currentUserRef() {
    final userId = FirebaseBackendService.currentUserId;
    if (userId == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unauthenticated',
        message: 'You must be signed in to use the wallet.',
      );
    }
    return FirebaseBackendService.users.doc(userId);
  }

  static Stream<WalletSummary> watchWalletSummary() {
    if (isDevPreviewMode()) {
      return Stream<WalletSummary>.value(
        const WalletSummary(balance: 384.90, currency: 'CNY'),
      );
    }

    return _currentUserRef().snapshots().map((snapshot) {
      final data = snapshot.data() ?? const <String, dynamic>{};
      final balance = (data['walletBalance'] as num?)?.toDouble() ??
          (data['balance'] as num?)?.toDouble() ??
          0.0;
      return WalletSummary(
        balance: balance,
        currency: data['walletCurrency'] as String? ?? 'CNY',
      );
    });
  }

  static Stream<List<PaymentRequest>> watchPaymentRequests() {
    if (isDevPreviewMode()) {
      return Stream<List<PaymentRequest>>.value(
        <PaymentRequest>[
          PaymentRequest(
            id: 'preview_pending',
            amount: 200,
            currency: 'CNY',
            status: PaymentRequestStatus.pending,
            createdAt: DateTime.now().subtract(const Duration(days: 1)),
          ),
          PaymentRequest(
            id: 'preview_approved',
            amount: 500,
            currency: 'CNY',
            status: PaymentRequestStatus.approved,
            createdAt: DateTime.now().subtract(const Duration(days: 7)),
          ),
        ],
      );
    }

    return _currentUserRef()
        .collection('payment_requests')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PaymentRequest.fromMap(doc.data(), doc.id))
            .toList());
  }

  static Future<String> submitPaymentRequest({
    required double amount,
    String currency = 'CNY',
  }) async {
    if (amount <= 0) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'invalid-argument',
        message: 'Payment request amount must be greater than zero.',
      );
    }

    if (isDevPreviewMode()) {
      return 'preview_payment_request';
    }

    final userRef = _currentUserRef();
    final requestRef = userRef.collection('payment_requests').doc();
    final now = FieldValue.serverTimestamp();

    await requestRef.set({
      'amount': amount,
      'currency': currency,
      'status': PaymentRequestStatus.pending,
      'createdAt': now,
      'updatedAt': now,
      'requestedBy': userRef.id,
    });

    return requestRef.id;
  }
}
