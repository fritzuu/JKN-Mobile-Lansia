import { AlertTriangle, CheckCircle2, Clock, ShieldCheck } from 'lucide-react';

export type BadgeTone = 'aktif' | 'terjadwal' | 'peringatan' | 'tutup';

interface StatusBadgeProps {
  tone: BadgeTone;
  label: string;
  isEkstra?: boolean;
}

const TONE_MAP: Record<BadgeTone, { box: string; Icon: typeof ShieldCheck }> = {
  aktif: {
    box: 'bg-[#ECFDF5] text-[#03543F] border border-[#10B981]',
    Icon: ShieldCheck,
  },
  terjadwal: {
    box: 'bg-[#EFF6FF] text-[#0A56B3] border border-[#60A5FA]',
    Icon: Clock,
  },
  peringatan: {
    box: 'bg-[#FFFBEB] text-[#92400E] border border-[#F59E0B]',
    Icon: AlertTriangle,
  },
  tutup: {
    box: 'bg-[#FEF2F2] text-[#B91C1C] border border-[#FCA5A5]',
    Icon: CheckCircle2,
  },
};

export function StatusBadge({ tone, label, isEkstra = false }: StatusBadgeProps) {
  const { box, Icon } = TONE_MAP[tone];
  const textSize = isEkstra ? 'text-[18px]' : 'text-[15px]';

  return (
    <span
      className={`inline-flex items-center gap-2 px-3 py-1.5 rounded-xl font-bold ${textSize} ${box}`}
    >
      <Icon className="w-5 h-5 shrink-0" aria-hidden="true" />
      <span>{label}</span>
    </span>
  );
}
