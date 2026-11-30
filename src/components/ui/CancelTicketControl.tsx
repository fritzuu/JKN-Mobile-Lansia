import { useState } from 'react';
import { Trash2 } from 'lucide-react';
import type { QueueTicket, VoicePrompt } from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from './AccessibleButton.tsx';
import { ConfirmDialog } from './ConfirmDialog.tsx';

interface CancelTicketControlProps {
  ticket: QueueTicket;
  isEkstra: boolean;
  onConfirmCancel: () => void;
  onSpeak: (prompt: VoicePrompt) => void;
}

export function CancelTicketControl({
  ticket,
  isEkstra,
  onConfirmCancel,
  onSpeak,
}: CancelTicketControlProps) {
  const [confirmOpen, setConfirmOpen] = useState(false);

  return (
    <>
      <AccessibleButton
        variant="danger-outline"
        size="lg"
        isEkstra={isEkstra}
        icon={<Trash2 className="w-6 h-6" />}
        onClick={() => {
          setConfirmOpen(true);
        }}
      >
        Batalkan Tiket Antrean
      </AccessibleButton>

      <ConfirmDialog
        open={confirmOpen}
        title="Batalkan Tiket Antrean?"
        description={`Anda akan membatalkan nomor antrean ${ticket.nomorAntrean} di ${ticket.namaFasilitas}.`}
        reassuranceText="Tenang, rujukan dokter dan kartu BPJS Anda tetap aktif dan tidak terhapus."
        confirmLabel="Ya, Batalkan Tiket"
        cancelLabel="Tidak, Simpan Tiket Saya"
        confirmVariant="danger"
        isEkstra={isEkstra}
        onConfirm={() => {
          setConfirmOpen(false);
          onConfirmCancel();
          onSpeak({
            clipId: 'ticket-cancelled',
            text: 'Antrean berhasil dibatalkan. Kartu BPJS dan rujukan Anda tetap aman.',
          });
        }}
        onCancel={() => {
          setConfirmOpen(false);
        }}
      />
    </>
  );
}
