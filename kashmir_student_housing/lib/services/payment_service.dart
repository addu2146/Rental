import 'dart:async';

import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum PaymentStatus { created, paid, failed, expired }

class PaymentResult {
  final PaymentStatus status;
  final String? paymentId;
  final String? orderId;
  final String? signature;
  final String? message;

  const PaymentResult({
    required this.status,
    this.paymentId,
    this.orderId,
    this.signature,
    this.message,
  });
}

class PaymentService {
  PaymentService({
    required String razorpayKeyId,
    SupabaseClient? client,
  })  : _client = client ?? Supabase.instance.client,
        _razorpayKeyId = razorpayKeyId {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onFailure);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _onExternalWallet);
  }

  final SupabaseClient _client;
  final String _razorpayKeyId;
  late final Razorpay _razorpay;

  final _controller = StreamController<PaymentResult>.broadcast();
  Stream<PaymentResult> get results => _controller.stream;

  Future<void> startFeaturedPayment({
    required String propertyId,
    required String ownerId,
    required int amountPaise,
    required String prefillPhone,
    String? prefillEmail,
  }) async {
    final orderPayload = await _client.functions.invoke(
      'create_razorpay_order',
      body: {
        'property_id': propertyId,
        'owner_id': ownerId,
        'amount_paise': amountPaise,
      },
    );

    final data = Map<String, dynamic>.from(orderPayload.data as Map);
    final orderId = data['razorpay_order_id'] as String;

    _razorpay.open({
      'key': _razorpayKeyId,
      'amount': amountPaise,
      'name': 'Kashmir Student Housing',
      'description': 'Featured listing (30 days)',
      'order_id': orderId,
      'prefill': {
        'contact': prefillPhone,
        'email': prefillEmail,
      },
      'theme': {'color': '#2196F3'},
    });
  }

  Future<void> verifyPayment({
    required String paymentId,
    required String orderId,
    required String signature,
  }) async {
    final verify = await _client.functions.invoke(
      'verify_razorpay_payment',
      body: {
        'razorpay_payment_id': paymentId,
        'razorpay_order_id': orderId,
        'razorpay_signature': signature,
      },
    );

    final success = (verify.data as Map<String, dynamic>)['verified'] as bool? ?? false;
    if (!success) {
      _controller.add(const PaymentResult(
        status: PaymentStatus.failed,
        message: 'Payment verification failed.',
      ));
      return;
    }

    _controller.add(PaymentResult(
      status: PaymentStatus.paid,
      paymentId: paymentId,
      orderId: orderId,
      signature: signature,
    ));
  }

  void _onSuccess(PaymentSuccessResponse response) {
    if (response.paymentId == null || response.orderId == null || response.signature == null) {
      _controller.add(const PaymentResult(
        status: PaymentStatus.failed,
        message: 'Payment response was incomplete.',
      ));
      return;
    }

    verifyPayment(
      paymentId: response.paymentId!,
      orderId: response.orderId!,
      signature: response.signature!,
    );
  }

  void _onFailure(PaymentFailureResponse response) {
    _controller.add(PaymentResult(
      status: PaymentStatus.failed,
      message: response.message,
    ));
  }

  void _onExternalWallet(ExternalWalletResponse response) {
    _controller.add(PaymentResult(
      status: PaymentStatus.created,
      message: 'External wallet selected: ${response.walletName ?? 'unknown'}',
    ));
  }

  void dispose() {
    _razorpay.clear();
    _controller.close();
  }
}
