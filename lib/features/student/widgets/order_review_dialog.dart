import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/order_provider.dart';

class OrderReviewDialog extends StatefulWidget {
  final String orderId;
  final String tokenNumber;
  final String shopName;

  const OrderReviewDialog({
    super.key,
    required this.orderId,
    required this.tokenNumber,
    required this.shopName,
  });

  static Future<void> show(
    BuildContext context, {
    required String orderId,
    required String tokenNumber,
    required String shopName,
  }) {
    return showDialog(
      context: context,
      builder: (_) => OrderReviewDialog(
        orderId: orderId,
        tokenNumber: tokenNumber,
        shopName: shopName,
      ),
    );
  }

  @override
  State<OrderReviewDialog> createState() => _OrderReviewDialogState();
}

class _OrderReviewDialogState extends State<OrderReviewDialog> {
  int _selectedRating = 5;
  final _commentController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  String _ratingLabel(int rating) {
    switch (rating) {
      case 1:
        return 'Needs Improvement';
      case 2:
        return 'Below Average';
      case 3:
        return 'Good';
      case 4:
        return 'Very Good';
      default:
        return 'Excellent!';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rate Your Order',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            '${widget.shopName} • Token #${widget.tokenNumber}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final starValue = index + 1;
              final isFilled = starValue <= _selectedRating;
              return IconButton(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                iconSize: 34,
                icon: Icon(
                  isFilled ? Icons.star_rounded : Icons.star_border_rounded,
                  color: isFilled ? Colors.amber.shade600 : Colors.grey,
                ),
                onPressed: () {
                  setState(() => _selectedRating = starValue);
                },
              );
            }),
          ),
          Text(
            _ratingLabel(_selectedRating),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _commentController,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Feedback (optional)',
              hintText: 'How was the food quality and prep speed?',
              alignLabelWithHint: true,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: const Text('Maybe Later'),
        ),
        ElevatedButton(
          onPressed: _isSaving
              ? null
              : () async {
                  setState(() => _isSaving = true);
                  await context.read<OrderProvider>().addOrderReview(
                        orderId: widget.orderId,
                        rating: _selectedRating,
                        reviewComment: _commentController.text,
                      );
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Thanks for your feedback!'),
                    ),
                  );
                },
          child: const Text('Submit Review'),
        ),
      ],
    );
  }
}
