import { ShieldAlert } from 'lucide-react';
import { AccessibleButton } from './AccessibleButton.tsx';

interface ConfirmDialogProps {
  open: boolean;
  title: string;
  description: string;
  reassuranceText?: string;
  confirmLabel: string;
  cancelLabel: string;
  confirmVariant?: 'primary' | 'danger';
  isEkstra?: boolean;
  onConfirm: () => void;
  onCancel: () => void;
}

export function ConfirmDialog({
  open,
  title,
  description,
  reassuranceText,
  confirmLabel,
  cancelLabel,
  confirmVariant = 'danger',
  isEkstra = false,
  onConfirm,
  onCancel,
}: ConfirmDialogProps) {
  if (!open) return null;

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-labelledby="confirm-dialog-title"
      className="absolute inset-0 z-50 flex items-center justify-center bg-[#0F172A]/80 p-4 overflow-y-auto"
    >
      <div className="w-full rounded-3xl bg-white border-2 border-[#0F172A] p-5 space-y-4 shadow-2xl my-auto">
        <div className="flex items-start gap-3">
          <div className="p-3 rounded-2xl bg-[#FEF2F2] border-2 border-[#991B1B] text-[#991B1B] shrink-0">
            <ShieldAlert className="w-7 h-7" aria-hidden="true" />
          </div>
          <h2
            id="confirm-dialog-title"
            className={`${isEkstra ? 'text-[26px]' : 'text-[22px]'} font-extrabold text-[#0F172A] leading-tight`}
          >
            {title}
          </h2>
        </div>

        <p className={`${isEkstra ? 'text-[21px]' : 'text-[18px]'} text-[#0F172A] leading-relaxed`}>
          {description}
        </p>

        {reassuranceText ? (
          <div className="rounded-2xl bg-[#ECFDF5] border-2 border-[#03543F] p-4">
            <p
              className={`${isEkstra ? 'text-[19px]' : 'text-[17px]'} font-bold text-[#03543F] leading-snug`}
            >
              {reassuranceText}
            </p>
          </div>
        ) : null}

        <div className="space-y-4 pt-2">
          <AccessibleButton
            variant={confirmVariant}
            size="xl"
            isEkstra={isEkstra}
            onClick={onConfirm}
          >
            {confirmLabel}
          </AccessibleButton>
          <AccessibleButton
            variant="secondary"
            size="xl"
            isEkstra={isEkstra}
            onClick={onCancel}
          >
            {cancelLabel}
          </AccessibleButton>
        </div>
      </div>
    </div>
  );
}
