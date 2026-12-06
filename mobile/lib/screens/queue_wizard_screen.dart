import 'package:flutter/material.dart';

import '../models/jkn_models.dart';
import '../state/jkn_controller.dart';
import '../theme/jkn_theme.dart';
import '../widgets/branch_booking_view.dart';
import '../widgets/elder_section_card.dart';
import '../widgets/fktp_booking_form.dart';
import '../widgets/fkrtl_booking_view.dart';
import '../widgets/queue_type_selector.dart';
import '../widgets/status_badge.dart';

/// Guided Online Queue & Tiered Referral Screen supporting:
/// - 3-option "Pilih Jenis Antrean" selector (FKTP, FKRTL, Kantor Cabang)
/// - FKTP registration with KK picker, auto-filled Faskes 1, and complaint validation
/// - Referral-gated FKRTL registration with auto-filled referral & 3-month validity
/// - Kantor Cabang administrative booking
class QueueWizardScreen extends StatefulWidget {
  const QueueWizardScreen({
    super.key,
    required this.controller,
    required this.palette,
  });

  final JknController controller;
  final JknPalette palette;

  @override
  State<QueueWizardScreen> createState() => _QueueWizardScreenState();
}

class _QueueWizardScreenState extends State<QueueWizardScreen> {
  QueueFlowType? _activeFlow;

  @override
  void initState() {
    super.initState();
    _syncInitialFlow();
  }

  @override
  void didUpdateWidget(covariant QueueWizardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller.initialQueueFlow !=
            widget.controller.initialQueueFlow ||
        oldWidget.controller.preselectedFacilityId !=
            widget.controller.preselectedFacilityId) {
      _syncInitialFlow();
    }
  }

  void _syncInitialFlow() {
    if (widget.controller.initialQueueFlow != null) {
      _activeFlow = widget.controller.initialQueueFlow;
      return;
    }
    final String? preselected = widget.controller.preselectedFacilityId;
    if (preselected == 'fac-dr-salman') {
      _activeFlow = QueueFlowType.fktp;
    } else if (preselected == 'fac-rs-oen') {
      _activeFlow = QueueFlowType.fkrtl;
    } else {
      _activeFlow = null;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.controller.setActiveQueueFlow(_activeFlow);
    });
  }

  void _changeFlow(QueueFlowType? flow) {
    setState(() => _activeFlow = flow);
    widget.controller.setActiveQueueFlow(flow);
  }

  String _headerBadgeLabel() {
    return switch (_activeFlow) {
      QueueFlowType.fktp => 'Klinik / Dokter Saya',
      QueueFlowType.fkrtl => 'Rumah Sakit Rujukan',
      QueueFlowType.kantorCabang => 'Kantor BPJS',
      null => 'Pilih Tujuan Antrean',
    };
  }

  String _headerTitle() {
    return switch (_activeFlow) {
      QueueFlowType.fktp => 'Periksa ke Klinik Saya',
      QueueFlowType.fkrtl => 'Lanjut ke Rumah Sakit',
      QueueFlowType.kantorCabang => 'Urus Kartu di Kantor BPJS',
      null => 'Ambil Antrean',
    };
  }

  @override
  Widget build(BuildContext context) {
    final JknPalette palette = widget.palette;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
      children: <Widget>[
        ElderSectionCard(
          palette: palette,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              Text(_headerTitle(), style: palette.cardTitleStyle),
              if (_activeFlow != null)
                ElderCompactButton(
                  key: const Key('queue-change-type-button'),
                  label: 'Ganti Tujuan',
                  icon: Icons.swap_horiz_rounded,
                  palette: palette,
                  tone: ElderCompactTone.neutral,
                  onPressed: () => _changeFlow(null),
                )
              else
                StatusBadge(
                  label: _headerBadgeLabel(),
                  palette: palette,
                  tone: StatusTone.info,
                ),
            ],
          ),
        ),
        SizedBox(height: palette.itemSpacing + 4),

        if (_activeFlow == null)
          ElderSectionCard(
            palette: palette,
            child: QueueTypeSelectorContent(
              controller: widget.controller,
              palette: palette,
              onSelectFlow: (QueueFlowType flow) => _changeFlow(flow),
            ),
          )
        else if (_activeFlow == QueueFlowType.fktp)
          FktpBookingForm(
            controller: widget.controller,
            palette: palette,
          )
        else if (_activeFlow == QueueFlowType.fkrtl)
          FkrtlBookingView(
            controller: widget.controller,
            palette: palette,
            onSwitchToFktp: () => _changeFlow(QueueFlowType.fktp),
          )
        else
          BranchBookingView(
            controller: widget.controller,
            palette: palette,
          ),
      ],
    );
  }
}
