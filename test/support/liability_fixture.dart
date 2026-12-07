import 'package:decimal/decimal.dart';
import 'package:khazana_domain/entities/liability.dart';

/// A [Liability] from the shared JSON fixtures, which use the TS field names.
Liability liabilityFromFixture(Map<String, dynamic> j) => Liability(
      id: j['id'] as String,
      vaultId: 'v',
      name: j['name'] as String,
      kind: LiabilityKind.fromKey(j['kind'] as String),
      principal: Decimal.parse(j['principal'] as String),
      aprPct: Decimal.parse(j['aprPct'] as String),
      termMonths: j['termMonths'] as int?,
      lender: j['lender'] as String?,
      emiAmount: j['emiAmount'] == null
          ? null
          : Decimal.parse(j['emiAmount'] as String),
      dueDay: j['dueDay'] as int?,
      instalmentsLeft: j['instalmentsLeft'] as int?,
    );
