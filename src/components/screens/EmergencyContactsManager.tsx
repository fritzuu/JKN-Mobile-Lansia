import { useState } from 'react';
import { Edit3, PhoneCall, Plus, Star, Trash2 } from 'lucide-react';
import { EmergencyContactSchema, type EmergencyContact } from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { ConfirmDialog } from '../ui/ConfirmDialog.tsx';

interface EmergencyContactsManagerProps {
  isEkstra: boolean;
  isJumbo?: boolean;
  contacts: readonly EmergencyContact[];
  onAdd: (payload: { nama: string; hubungan: string; nomorHp: string; utama?: boolean }) => void;
  onUpdate: (updated: EmergencyContact) => void;
  onSetPrimary: (id: string) => void;
  onRemove: (id: string) => void;
  onRequestCall: (contact: EmergencyContact) => void;
}

const RELATION_CHIPS = ['Anak', 'Pasangan', 'Dokter', 'Tetangga'] as const;

export function EmergencyContactsManager({
  isEkstra,
  isJumbo = false,
  contacts,
  onAdd,
  onUpdate,
  onSetPrimary,
  onRemove,
  onRequestCall,
}: EmergencyContactsManagerProps) {
  const [formOpen, setFormOpen] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [nama, setNama] = useState('');
  const [hubungan, setHubungan] = useState('Anak');
  const [nomorHp, setNomorHp] = useState('');
  const [makePrimary, setMakePrimary] = useState(false);
  const [formError, setFormError] = useState<string | null>(null);
  const [pendingDelete, setPendingDelete] = useState<EmergencyContact | null>(null);

  const bodySize = isEkstra ? 'text-[19px]' : 'text-[17px]';
  const inputClass =
    'w-full min-h-[56px] rounded-2xl border-2 border-[#CBD5E1] bg-[#FFFFFF] px-4 py-3 text-[18px] font-bold text-[#0F172A] focus:border-[#0A56B3] focus:outline-none';

  const resetForm = () => {
    setFormOpen(false);
    setEditingId(null);
    setNama('');
    setHubungan('Anak');
    setNomorHp('');
    setMakePrimary(false);
    setFormError(null);
  };

  const openEdit = (contact: EmergencyContact) => {
    setEditingId(contact.id);
    setNama(contact.nama);
    setHubungan(contact.hubungan);
    setNomorHp(contact.nomorHp);
    setMakePrimary(contact.utama);
    setFormError(null);
    setFormOpen(true);
  };

  const handleSave = () => {
    const candidate = {
      id: editingId ?? 'temp-id',
      nama: nama.trim(),
      hubungan: hubungan.trim(),
      nomorHp: nomorHp.trim(),
      utama: makePrimary,
    };
    const parsed = EmergencyContactSchema.safeParse(candidate);
    if (!parsed.success) {
      setFormError(parsed.error.issues[0]?.message ?? 'Periksa kembali data kontak darurat.');
      return;
    }

    if (editingId) {
      onUpdate(parsed.data);
    } else {
      onAdd({
        nama: parsed.data.nama,
        hubungan: parsed.data.hubungan,
        nomorHp: parsed.data.nomorHp,
        utama: parsed.data.utama,
      });
    }
    resetForm();
  };

  return (
    <div className="space-y-3" role="region" aria-label="Daftar Kontak Darurat Keluarga">
      <div className="flex items-center justify-between gap-2">
        <h2 className={`${isEkstra ? 'text-[22px]' : 'text-[19px]'} font-extrabold text-[#0F172A]`}>
          Kontak Darurat Anda ({contacts.length})
        </h2>
        {!formOpen ? (
          <button
            type="button"
            onClick={() => {
              resetForm();
              setFormOpen(true);
            }}
            className="min-h-[48px] px-3.5 py-2 rounded-xl border-2 border-[#0A56B3] bg-[#EFF6FF] text-[#0A56B3] font-extrabold text-[15px] flex items-center gap-1.5 cursor-pointer"
          >
            <Plus className="w-5 h-5" aria-hidden="true" />
            <span>Tambah Kontak</span>
          </button>
        ) : null}
      </div>

      {formOpen ? (
        <div className="rounded-3xl bg-[#FFFFFF] border-2 border-[#0A56B3] p-4 space-y-3">
          <h3 className="text-[19px] font-extrabold text-[#0F172A]">
            {editingId ? 'Ubah Kontak Darurat' : 'Tambah Kontak Darurat Baru'}
          </h3>

          {formError ? (
            <p role="alert" className="rounded-xl bg-[#FEF2F2] border-2 border-[#991B1B] p-3 text-[#991B1B] font-bold text-[16px]">
              {formError}
            </p>
          ) : null}

          <label className="block space-y-1">
            <span className="block text-[16px] font-extrabold text-[#0F172A]">Nama Kontak</span>
            <input
              type="text"
              value={nama}
              onChange={(e) => {
                setNama(e.target.value);
                setFormError(null);
              }}
              placeholder="Contoh: Pak Joko / Mbak Rina"
              className={inputClass}
            />
          </label>

          <div className="space-y-1.5">
            <span className="block text-[16px] font-extrabold text-[#0F172A]">Hubungan</span>
            <div className="grid grid-cols-2 gap-2">
              {RELATION_CHIPS.map((rel) => {
                const active = hubungan === rel;
                return (
                  <button
                    key={rel}
                    type="button"
                    aria-pressed={active}
                    onClick={() => {
                      setHubungan(rel);
                    }}
                    className={`min-h-[48px] rounded-xl border-2 font-extrabold text-[15px] cursor-pointer ${
                      active
                        ? 'bg-[#0A56B3] text-[#FFFFFF] border-[#08428A]'
                        : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
                    }`}
                  >
                    {rel}
                  </button>
                );
              })}
            </div>
          </div>

          <label className="block space-y-1">
            <span className="block text-[16px] font-extrabold text-[#0F172A]">Nomor HP / WA</span>
            <input
              type="tel"
              value={nomorHp}
              onChange={(e) => {
                setNomorHp(e.target.value);
                setFormError(null);
              }}
              placeholder="Contoh: 0812-3344-5566"
              className={`${inputClass} font-mono`}
            />
          </label>

          <button
            type="button"
            aria-pressed={makePrimary}
            onClick={() => {
              setMakePrimary((prev) => !prev);
            }}
            className={`w-full min-h-[52px] rounded-2xl border-2 px-4 py-2.5 font-extrabold text-[16px] flex items-center justify-between cursor-pointer ${
              makePrimary
                ? 'bg-[#EFF6FF] border-[#0A56B3] text-[#0A56B3]'
                : 'bg-[#F8FAFC] border-[#CBD5E1] text-[#0F172A]'
            }`}
          >
            <span>Jadikan Kontak Utama (Paling Atas)</span>
            <Star className={`w-5 h-5 ${makePrimary ? 'fill-current' : ''}`} aria-hidden="true" />
          </button>

          <div className="space-y-2.5 pt-1">
            <AccessibleButton variant="primary" size="lg" isEkstra={isEkstra} onClick={handleSave}>
              Simpan Kontak Darurat
            </AccessibleButton>
            <AccessibleButton variant="secondary" size="lg" isEkstra={isEkstra} onClick={resetForm}>
              Batal
            </AccessibleButton>
          </div>
        </div>
      ) : null}

      {contacts.length === 0 ? (
        <div className="rounded-2xl bg-[#FFFBEB] border-2 border-[#92400E] p-4 text-[#92400E] font-bold text-[17px]">
          Belum ada kontak darurat tersimpan. Tekan &ldquo;Tambah Kontak&rdquo; di atas.
        </div>
      ) : (
        <div className="space-y-3">
          {contacts.map((contact) => (
            <div
              key={contact.id}
              className={`rounded-3xl bg-[#FFFFFF] border-2 p-4 space-y-3 ${
                contact.utama ? 'border-[#03543F]' : 'border-[#CBD5E1]'
              }`}
            >
              <div className="flex items-start justify-between gap-2">
                <div>
                  <div className="flex flex-wrap items-center gap-2">
                    <h3 className={`${isEkstra ? 'text-[21px]' : 'text-[19px]'} font-extrabold text-[#0F172A]`}>
                      {contact.nama} ({contact.hubungan})
                    </h3>
                    {contact.utama ? (
                      <span className="px-2.5 py-0.5 rounded-lg bg-[#ECFDF5] border border-[#03543F] text-[#03543F] text-[14px] font-extrabold">
                        UTAMA
                      </span>
                    ) : null}
                  </div>
                  <p className={`${bodySize} font-mono font-bold text-[#334155] mt-0.5`}>
                    {contact.nomorHp}
                  </p>
                </div>
              </div>

              <AccessibleButton
                variant={contact.utama ? 'primary' : 'amber'}
                size="xl"
                isEkstra={isEkstra}
                icon={<PhoneCall className="w-6 h-6" />}
                onClick={() => {
                  onRequestCall(contact);
                }}
              >
                Telepon {contact.nama}
              </AccessibleButton>

              <div className={`grid gap-2 ${isJumbo ? 'grid-cols-1' : 'grid-cols-3'}`}>
                {!contact.utama ? (
                  <button
                    type="button"
                    onClick={() => {
                      onSetPrimary(contact.id);
                    }}
                    className={`min-h-[56px] rounded-xl border-2 border-[#0A56B3] bg-[#EFF6FF] text-[#0A56B3] font-extrabold px-2 cursor-pointer ${
                      isJumbo ? 'text-[17px]' : 'text-[15px]'
                    }`}
                  >
                    Jadikan Utama
                  </button>
                ) : (
                  <div
                    className={`min-h-[56px] rounded-xl border border-[#E2E8F0] bg-[#F8FAFC] text-[#334155] font-bold flex items-center justify-center ${
                      isJumbo ? 'text-[17px]' : 'text-[15px]'
                    }`}
                  >
                    Prioritas #1
                  </div>
                )}

                <button
                  type="button"
                  onClick={() => {
                    openEdit(contact);
                  }}
                  aria-label={`Ubah kontak ${contact.nama}`}
                  className={`min-h-[56px] rounded-xl border-2 border-[#0F172A] bg-[#FFFFFF] text-[#0F172A] font-extrabold flex items-center justify-center gap-1.5 cursor-pointer ${
                    isJumbo ? 'text-[17px]' : 'text-[15px]'
                  }`}
                >
                  <Edit3 className="w-4 h-4" aria-hidden="true" />
                  <span>Ubah</span>
                </button>

                <button
                  type="button"
                  onClick={() => {
                    setPendingDelete(contact);
                  }}
                  aria-label={`Hapus kontak ${contact.nama}`}
                  className={`min-h-[56px] rounded-xl border-2 border-[#991B1B] bg-[#FFFFFF] text-[#991B1B] font-extrabold flex items-center justify-center gap-1.5 cursor-pointer ${
                    isJumbo ? 'text-[17px]' : 'text-[15px]'
                  }`}
                >
                  <Trash2 className="w-4 h-4" aria-hidden="true" />
                  <span>Hapus</span>
                </button>
              </div>
            </div>
          ))}
        </div>
      )}

      <ConfirmDialog
        open={pendingDelete !== null}
        title="Hapus Kontak Darurat?"
        description={`Anda akan menghapus ${pendingDelete?.nama ?? ''} (${pendingDelete?.hubungan ?? ''}) dari daftar kontak darurat.`}
        reassuranceText="Anda bisa menambahkan kembali kontak keluarga kapan saja."
        confirmLabel="Ya, Hapus Kontak"
        cancelLabel="Batal, Simpan Kontak"
        confirmVariant="danger"
        isEkstra={isEkstra}
        onConfirm={() => {
          if (pendingDelete) {
            onRemove(pendingDelete.id);
          }
          setPendingDelete(null);
        }}
        onCancel={() => {
          setPendingDelete(null);
        }}
      />
    </div>
  );
}
