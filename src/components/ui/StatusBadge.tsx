import { AlertTriangle, CheckCircle2, Clock, ShieldCheck } from 'lucide-react';

export type BadgeTone = 'aktif' | 'terjadwal' | 'peringatan' | 'tutup';

interface StatusBadgeProps {
  tone: BadgeTone;
  label: string;
  isEkstra?: boolean;
}

const TONE_MAP: Record<BadgeTone, { box: string; Icon: typeof ShieldCheck }> = {
  aktif: {
    box: 'bg-[#ECFDF5] text-[#03543F] border-2 border-[#03543F]',
    Icon: ShieldCheck,
  },
  terjadwal: {
    box: 'bg-[#EFF6FF] text-[#0A4D8C] border-2 border-[#0A4D8C]',
    Icon: Clock,
  },
  peringatan: {
    box: 'bg-[#FFFBEB] text-[#92400E] border-2 border-[#B45309]',
    Icon: AlertTriangle,
  },
  tutup: {
    box: 'bg-[#FEF2F2] text-[#991B1B] border-2 border-[#991B1B]',
    Icon: CheckCircle2,
  },
};

export function StatusBadge({ tone, label, isEkstra = false }: StatusBadgeProps) {
  const { box, Icon } = TONE_MAP[tone];
  const textSize = isEkstra ? 'text-[19px]' : 'text-[16px]';

  return (
    <span
      className={`inline-flex items-center gap-2 px-3.5 py-2 rounded-xl font-bold ${textSize} ${box}`}
    >
      <Icon className="w-5 h-5 shrink-0" aria-hidden="true" />
      <span>{label}</span>
    </span>
  );
}
