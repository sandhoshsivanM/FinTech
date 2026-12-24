import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:khazana_domain/entities/holding.dart';
import 'package:khazana_domain/entities/sip.dart';
import 'package:khazana_domain/services/sip_schedule.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/money_format.dart';

const kStepUpChoices = [5, 10, 15, 20];

/// How often the amount rises. Null is "each April", how plans worked before
/// the interval existed.
const kStepUpEveryChoices = <(int?, String)>[
  (1, 'Every month'),
  (3, 'Every 3 months'),
  (6, 'Every 6 months'),
  (12, 'Every year'),
  (null, 'Each April'),
];

/// The fields of one SIP plan: amount, date, start and step-up. One copy,
/// used by Add a SIP and by Add lot, so a SIP is set up the same way wherever
/// the user starts it.
class SipFieldsController extends ChangeNotifier {
  SipFieldsController({SipPlan? from})
    : amount = TextEditingController(text: from?.amount.toString() ?? ''),
      cap = TextEditingController(text: from?.stepUpCap?.toString() ?? ''),
      day = from?.dayOfMonth ?? DateTime.now().day,
      start = from?.startDate ?? CalendarDate.of(DateTime.now()),
      stepOn = (from?.stepUpPct ?? 0) > 0,
      step = (from?.stepUpPct ?? 0) > 0 ? from!.stepUpPct : 10,
      // A new plan steps up on its own anniversary; an edited one keeps what
      // it had.
      every = from == null ? 12 : (from.stepUpPct > 0 ? from.stepUpEvery : 12) {
    amount.addListener(notifyListeners);
    cap.addListener(notifyListeners);
  }

  final TextEditingController amount;
  final TextEditingController cap;
  int day;
  CalendarDate start;
  bool stepOn;
  int step;
  int? every;

  /// Set once the user picks a start date, so a default never overwrites it.
  bool startTouched = false;

  void update(void Function(SipFieldsController c) change) {
    change(this);
    notifyListeners();
  }

  static Decimal? _num(String s) =>
      Decimal.tryParse(s.trim().replaceAll(',', ''));

  Decimal? get amountValue => _num(amount.text);

  /// Blank, unparseable or not above the first amount means no cap.
  Decimal? get capValue {
    final c = _num(cap.text);
    final a = amountValue;
    return c == null || a == null || c <= a ? null : c;
  }

  bool get valid => (amountValue ?? Decimal.zero) > Decimal.zero;

  SipPlan toPlan({
    required String id,
    required String vaultId,
    required String instrumentId,
    required String name,
    required AssetType assetType,
    bool remind = true,
    bool active = true,
  }) => SipPlan(
    id: id,
    vaultId: vaultId,
    instrumentId: instrumentId,
    name: name,
    assetType: assetType,
    amount: amountValue!,
    dayOfMonth: day,
    startDate: start,
    stepUpPct: stepOn ? step : 0,
    stepUpEvery: stepOn ? every : null,
    stepUpCap: stepOn ? capValue : null,
    remind: remind,
    active: active,
  );

  /// "Starts at ₹1,000; a year later it is ₹3,138."
  String? preview() {
    if (!stepOn || !valid) return null;
    final draft = toPlan(
      id: '',
      vaultId: '',
      instrumentId: '',
      name: '',
      assetType: AssetType.equityMf,
    );
    final first = firstDue(draft);
    final later = dueDateIn(draft, first.year + 1, first.month);
    return 'Starts at ${Money.whole(amountOn(draft, first))}; '
        'a year later it is ${Money.whole(amountOn(draft, later))}.';
  }

  @override
  void dispose() {
    amount.dispose();
    cap.dispose();
    super.dispose();
  }
}

class SipPlanFields extends StatelessWidget {
  const SipPlanFields({super.key, required this.controller});

  final SipFieldsController controller;

  Future<void> _pickStart(BuildContext context) async {
    final d = await showDatePicker(
      context: context,
      initialDate: controller.start.toDateTime(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (d != null) {
      controller.update((c) {
        c.start = CalendarDate.of(d);
        c.startTouched = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final c = controller;
      final label = Theme.of(context).textTheme.labelLarge;
      final preview = c.preview();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('sip-amount'),
            controller: c.amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Amount each month',
              prefixText: '₹',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  // Rebuilt when a default moves the day (Add lot sets it from
                  // the purchase date).
                  key: ValueKey('sip-day-${c.day}'),
                  // Half a phone's width is too narrow for "23 of month" at
                  // larger text sizes: fill the field and ellipsize instead of
                  // overflowing.
                  isExpanded: true,
                  dropdownColor: AppTheme.menuSurface(context),
                  initialValue: c.day,
                  decoration: const InputDecoration(labelText: 'SIP date'),
                  items: [
                    for (var d = 1; d <= 31; d++)
                      DropdownMenuItem(
                        value: d,
                        child: Text(
                          d >= 29 ? '$d (or month end)' : '$d of month',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => c.update((c) => c.day = v ?? c.day),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: InkWell(
                  onTap: () => _pickStart(context),
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Starts'),
                    child: Text(
                      DateFormat('d MMM y').format(c.start.toDateTime()),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            key: const Key('sip-step-up'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Step-up'),
            subtitle: const Text('Raise the amount as you go'),
            value: c.stepOn,
            onChanged: (v) => c.update((c) => c.stepOn = v),
          ),
          if (c.stepOn) ...[
            Text('Raise by', style: label),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final p in kStepUpChoices)
                  ChoiceChip(
                    label: Text('$p%'),
                    selected: c.step == p,
                    onSelected: (_) => c.update((c) => c.step = p),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text('How often', style: label),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final (months, text) in kStepUpEveryChoices)
                  ChoiceChip(
                    key: ValueKey('step-every-${months ?? 'april'}'),
                    label: Text(text),
                    selected: c.every == months,
                    onSelected: (_) => c.update((c) => c.every = months),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const Key('step-cap'),
              controller: c.cap,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Stop at (optional)',
                prefixText: '₹',
                helperText:
                    'The amount never goes above this. Blank = no limit.',
              ),
            ),
            if (preview != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(preview, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ],
      );
    },
  );
}
