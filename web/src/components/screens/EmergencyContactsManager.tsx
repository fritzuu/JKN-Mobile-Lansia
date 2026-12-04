import { type ReactNode, useState } from 'react';
import {
  ArrowUpToLine,
  Check,
  Edit3,
  PhoneCall,
  Plus,
  ShieldCheck,
  SlidersHorizontal,
  Star,
  Trash2,
  X,
} from 'lucide-react';
import {
  EmergencyContactSchema,
  normalizeEmergencyContacts,
  type EmergencyContact,
} from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from '../ui/AccessibleButton.tsx';
import { ConfirmDialog } from '../ui/ConfirmDialog.tsx';

interface EmergencyContactsManagerProps {
  isEkstra: boolean;
  isJumbo?: boolean;
  contacts: readonly EmergencyContact[];
  urgentServicesSlot?: ReactNode;
  onAdd: (payload: { nama: string; hubungan: string; nomorHp: string; utama?: boolean }) => void;
  onUpdate: (updated: EmergencyContact) => void;
  onSetPrimary: (id: string) => void;
  onRemove: (id: string) => void;
  onRequestCall: (contact: EmergencyContact) => void;
}

const RELATION_CHIPS = ['Anak', 'Pasangan', 'Dokter', 'Tetangga / RT'] as const;

function normalizeRelationChoice(raw: string): string {
  const cleaned = raw.trim();
  const lower = cleaned.toLowerCase();
  if (lower === 'tetangga' || lower === 'tetangga / ketua rt' || lower === 'tetangga / rt') {
    return 'Tetangga / RT';
  }
  return cleaned || 'Anak';
}

interface ContactCardProps {
  contact: EmergencyContact;
  isPrimaryHero: boolean;
  manageMode: boolean;
  isEkstra: boolean;
  isJumbo: boolean;
  bodySize: string;
  onRequestCall: (contact: EmergencyContact) => void;
  onSetPrimary: (contact: EmergencyContact) => void;
  onEdit: (contact: EmergencyContact) => void;
  onDelete: (contact: EmergencyContact) => void;
}

function ContactCard({
  contact,
  isPrimaryHero,
  manageMode,
  isEkstra,
  isJumbo,
  bodySize,
  onRequestCall,
  onSetPrimary,
  onEdit,
  onDelete,
}: ContactCardProps) {
  return (
    <article
      data-testid={`contact-card-${contact.id}`}
      className={`rounded-3xl bg-[#FFFFFF] border-2 p-4 space-y-3 shadow-sm ${
        isPrimaryHero ? 'border-[#03543F]' : 'border-[#CBD5E1]'
      }`}
    >
      <div className="space-y-1">
        {isPrimaryHero ? (
          <div className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-[#ECFDF5] border border-[#03543F] text-[#03543F] text-[14px] font-extrabold">
            <ShieldCheck className="w-4 h-4 shrink-0" aria-hidden="true" />
            <span>PRIORITAS #1 • KONTAK UTAMA</span>
          </div>
        ) : null}

        <h3
          className={`${
            isPrimaryHero
              ? isEkstra
                ? 'text-[23px]'
                : 'text-[20px]'
              : isEkstra
                ? 'text-[21px]'
                : 'text-[18px]'
          } font-extrabold text-[#0F172A] pt-0.5`}
        >
          {contact.nama} ({contact.hubungan})
        </h3>
        <p className={`${bodySize} font-mono font-bold text-[#334155] tabular-nums`}>
          {contact.nomorHp}
        </p>
        {isPrimaryHero ? (
          <p className="text-[15px] text-[#334155]">
            Ketuk tombol biru di bawah untuk langsung menelepon keluarga utama.
          </p>
        ) : null}
      </div>

      <AccessibleButton
        variant={isPrimaryHero ? 'primary' : 'amber'}
        size="xl"
        isEkstra={isEkstra}
        icon={<PhoneCall className="w-6 h-6" />}
        onClick={() => {
          onRequestCall(contact);
        }}
      >
        {isPrimaryHero ? `Telepon ${contact.nama} Sekarang` : `Telepon ${contact.nama}`}
      </AccessibleButton>

      {manageMode ? (
        <div className="pt-1 space-y-3 border-t border-[#E2E8F0]">
          {!contact.utama ? (
            <button
              type="button"
              onClick={() => {
                onSetPrimary(contact);
              }}
              className={`w-full min-h-[56px] rounded-2xl border-2 border-[#0A56B3] bg-[#EFF6FF] text-[#0A56B3] font-extrabold px-4 py-2.5 flex items-center justify-center gap-2 cursor-pointer ${
                isJumbo ? 'text-[18px]' : 'text-[16px]'
              }`}
            >
              <ArrowUpToLine className="w-5 h-5 shrink-0" aria-hidden="true" />
              <span>Jadikan Prioritas #1 (Pindah ke Atas)</span>
            </button>
          ) : null}

          <div className={`grid gap-3 ${isJumbo ? 'grid-cols-1' : 'grid-cols-2'}`}>
            <button
              type="button"
              onClick={() => {
                onEdit(contact);
              }}
              aria-label={`Ubah kontak ${contact.nama}`}
              className={`min-h-[56px] rounded-2xl border-2 border-[#0F172A] bg-[#FFFFFF] text-[#0F172A] font-extrabold flex items-center justify-center gap-2 px-3 cursor-pointer ${
                isJumbo ? 'text-[18px]' : 'text-[16px]'
              }`}
            >
              <Edit3 className="w-5 h-5" aria-hidden="true" />
              <span>Ubah Data</span>
            </button>

            <button
              type="button"
              onClick={() => {
                onDelete(contact);
              }}
              aria-label={`Hapus kontak ${contact.nama}`}
              className={`min-h-[56px] rounded-2xl border-2 border-[#991B1B] bg-[#FEF2F2] text-[#991B1B] font-extrabold flex items-center justify-center gap-2 px-3 cursor-pointer ${
                isJumbo ? 'text-[18px]' : 'text-[16px]'
              }`}
            >
              <Trash2 className="w-5 h-5" aria-hidden="true" />
              <span>Hapus</span>
            </button>
          </div>
        </div>
      ) : null}
    </article>
  );
}

interface ContactFormModalProps {
  open: boolean;
  editingContact: EmergencyContact | null;
  totalContacts: number;
  isEkstra: boolean;
  isJumbo: boolean;
  onClose: () => void;
  onSubmit: (payload: {
    id?: string;
    nama: string;
    hubungan: string;
    nomorHp: string;
    utama: boolean;
  }) => void;
}

function ContactFormModal({
  open,
  editingContact,
  totalContacts,
  isEkstra,
  isJumbo,
  onClose,
  onSubmit,
}: ContactFormModalProps) {
  const initialRelation = normalizeRelationChoice(editingContact?.hubungan ?? 'Anak');
  const [nama, setNama] = useState(editingContact?.nama ?? '');
  const [hubungan, setHubungan] = useState(initialRelation);
  const [nomorHp, setNomorHp] = useState(editingContact?.nomorHp ?? '');
  const [makePrimary, setMakePrimary] = useState(
    editingContact?.utama ?? totalContacts === 0,
  );
  const [formError, setFormError] = useState<string | null>(null);

  if (!open) return null;

  const relationOptions = RELATION_CHIPS.includes(initialRelation as (typeof RELATION_CHIPS)[number])
    ? [...RELATION_CHIPS]
    : [...RELATION_CHIPS, initialRelation];
  const isLockedPrimary = Boolean(editingContact?.utama && totalContacts > 1);
  const inputClass =
    'w-full min-h-[56px] rounded-2xl border-2 border-[#CBD5E1] bg-[#FFFFFF] px-4 py-3 text-[18px] font-bold text-[#0F172A] focus:border-[#0A56B3] focus:outline-none';

  const handleSave = () => {
    const cleanDigits = nomorHp.replace(/[^0-9]/g, '');
    if (nama.trim().length < 2) {
      setFormError('Isi nama kontak minimal 2 huruf (contoh: Ibu Sari).');
      return;
    }
    if (cleanDigits.length < 8 || cleanDigits.length > 16) {
      setFormError('Masukkan nomor HP atau telepon yang valid (8–16 angka).');
      return;
    }
    const parsed = EmergencyContactSchema.safeParse({
      id: editingContact?.id ?? 'temp-id',
      nama: nama.trim(),
      hubungan: hubungan.trim(),
      nomorHp: nomorHp.trim(),
      utama: isLockedPrimary ? true : makePrimary,
    });
    if (!parsed.success) {
      setFormError(parsed.error.issues[0]?.message ?? 'Periksa kembali data kontak darurat.');
      return;
    }
    onSubmit({
      id: editingContact?.id,
      nama: parsed.data.nama,
      hubungan: parsed.data.hubungan,
      nomorHp: parsed.data.nomorHp,
      utama: parsed.data.utama,
    });
  };

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-labelledby="contact-form-dialog-title"
      className="absolute inset-0 z-50 flex items-center justify-center bg-[#0F172A]/75 p-4 overflow-y-auto"
    >
      <div className="w-full max-h-[92%] overflow-y-auto rounded-3xl bg-[#FFFFFF] border-2 border-[#0F172A] p-5 space-y-4 shadow-2xl my-auto">
        <div className="flex items-start justify-between gap-3">
          <div>
            <h3
              id="contact-form-dialog-title"
              className={`${isEkstra ? 'text-[23px]' : 'text-[20px]'} font-extrabold text-[#0F172A]`}
            >
              {editingContact ? `Ubah Data: ${editingContact.nama}` : 'Tambah Kontak Keluarga'}
            </h3>
            <p className="text-[15px] text-[#334155]">
              Isi nama dan nomor yang mudah dihubungi saat darurat.
            </p>
          </div>
          <button
            type="button"
            aria-label="Tutup form kontak"
            onClick={onClose}
            className="min-w-[48px] min-h-[48px] rounded-2xl bg-[#EFF6FF] border border-[#CBD5E1] text-[#0F172A] flex items-center justify-center shrink-0 cursor-pointer"
          >
            <X className="w-6 h-6" aria-hidden="true" />
          </button>
        </div>

        {formError ? (
          <p
            role="alert"
            className="rounded-2xl bg-[#FEF2F2] border-2 border-[#991B1B] p-3.5 text-[#991B1B] font-bold text-[16px]"
          >
            {formError}
          </p>
        ) : null}

        <label className="block space-y-1.5">
          <span className="block text-[16px] font-extrabold text-[#0F172A]">
            Nama Panggilan / Lengkap
          </span>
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

        <div className="space-y-2">
          <span className="block text-[16px] font-extrabold text-[#0F172A]">
            Hubungan dengan Pasien
          </span>
          <div className={`grid gap-2.5 ${isJumbo ? 'grid-cols-1' : 'grid-cols-2'}`}>
            {relationOptions.map((rel) => {
              const active = hubungan === rel;
              return (
                <button
                  key={rel}
                  type="button"
                  aria-pressed={active}
                  onClick={() => {
                    setHubungan(rel);
                  }}
                  className={`min-h-[56px] rounded-2xl border-2 px-3 py-2.5 font-extrabold text-[16px] flex items-center justify-center gap-1.5 cursor-pointer ${
                    active
                      ? 'bg-[#0A56B3] text-[#FFFFFF] border-[#08428A]'
                      : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
                  }`}
                >
                  {active ? <Check className="w-4 h-4 shrink-0" aria-hidden="true" /> : null}
                  <span>{rel}</span>
                </button>
              );
            })}
          </div>
        </div>

        <label className="block space-y-1.5">
          <span className="block text-[16px] font-extrabold text-[#0F172A]">
            Nomor HP / Telepon
          </span>
          <input
            type="tel"
            value={nomorHp}
            onChange={(e) => {
              setNomorHp(e.target.value);
              setFormError(null);
            }}
            placeholder="Contoh: 0812-3344-5566"
            className={`${inputClass} font-mono tabular-nums`}
          />
        </label>

        {isLockedPrimary ? (
          <div className="rounded-2xl bg-[#ECFDF5] border-2 border-[#03543F] p-4 space-y-1">
            <div className="flex items-center justify-between gap-2">
              <span className="text-[17px] font-extrabold text-[#03543F]">
                Sedang Menjadi Kontak Utama (#1)
              </span>
              <ShieldCheck className="w-5 h-5 text-[#03543F] shrink-0" aria-hidden="true" />
            </div>
            <p className="text-[15px] text-[#03543F]">
              Untuk memindahkan prioritas utama, pilih &ldquo;Jadikan Prioritas #1&rdquo; pada
              kontak lain.
            </p>
          </div>
        ) : (
          <button
            type="button"
            aria-pressed={makePrimary}
            onClick={() => {
              setMakePrimary((prev) => !prev);
            }}
            className={`w-full min-h-[64px] rounded-2xl border-2 p-4 text-left flex items-center justify-between gap-3 cursor-pointer ${
              makePrimary
                ? 'bg-[#EFF6FF] border-[#0A56B3] text-[#0C2D57]'
                : 'bg-[#F8FAFC] border-[#CBD5E1] text-[#0F172A]'
            }`}
          >
            <div className="space-y-0.5">
              <span className="block font-extrabold text-[17px]">
                Jadikan Kontak Utama (#1)
              </span>
              <span className="block text-[14px] text-[#334155]">
                Selalu tampil paling atas untuk panggilan darurat 1 ketukan.
              </span>
            </div>
            <Star
              className={`w-6 h-6 shrink-0 ${
                makePrimary ? 'fill-[#0A56B3] text-[#0A56B3]' : 'text-[#64748B]'
              }`}
              aria-hidden="true"
            />
          </button>
        )}

        <div className="space-y-2.5 pt-1">
          <AccessibleButton variant="primary" size="xl" isEkstra={isEkstra} onClick={handleSave}>
            Simpan Kontak Darurat
          </AccessibleButton>
          <AccessibleButton variant="secondary" size="lg" isEkstra={isEkstra} onClick={onClose}>
            Batal / Tutup
          </AccessibleButton>
        </div>
      </div>
    </div>
  );
}

export function EmergencyContactsManager({
  isEkstra,
  isJumbo = false,
  contacts,
  urgentServicesSlot,
  onAdd,
  onUpdate,
  onSetPrimary,
  onRemove,
  onRequestCall,
}: EmergencyContactsManagerProps) {
  const [manageMode, setManageMode] = useState(false);
  const [modalOpen, setModalOpen] = useState(false);
  const [editingContact, setEditingContact] = useState<EmergencyContact | null>(null);
  const [formKey, setFormKey] = useState(0);
  const [pendingDelete, setPendingDelete] = useState<EmergencyContact | null>(null);
  const [actionNotice, setActionNotice] = useState<string | null>(null);

  const orderedContacts = normalizeEmergencyContacts(contacts);
  const primaryContact = orderedContacts[0] ?? null;
  const secondaryContacts = orderedContacts.slice(1);
  const bodySize = isEkstra ? 'text-[19px]' : 'text-[17px]';

  const openAddModal = () => {
    setEditingContact(null);
    setFormKey((k) => k + 1);
    setModalOpen(true);
  };

  const openEditModal = (contact: EmergencyContact) => {
    setEditingContact(contact);
    setFormKey((k) => k + 1);
    setModalOpen(true);
  };

  const handleSetPrimary = (contact: EmergencyContact) => {
    onSetPrimary(contact.id);
    setActionNotice(`${contact.nama} dijadikan Kontak Utama (#1) di paling atas.`);
  };

  const handleRequestCall = (contact: EmergencyContact) => {
    setActionNotice(null);
    onRequestCall(contact);
  };

  return (
    <div className="space-y-4" role="region" aria-label="Daftar Kontak Darurat Keluarga">
      {actionNotice ? (
        <div
          role="status"
          className="rounded-2xl bg-[#ECFDF5] border border-[#10B981] p-3.5 text-[#03543F] font-extrabold text-[16px]"
        >
          {actionNotice}
        </div>
      ) : null}

      {/* ZONA 1A: Hero Kontak Utama (#1) */}
      {primaryContact ? (
        <ContactCard
          contact={primaryContact}
          isPrimaryHero
          manageMode={manageMode}
          isEkstra={isEkstra}
          isJumbo={isJumbo}
          bodySize={bodySize}
          onRequestCall={handleRequestCall}
          onSetPrimary={handleSetPrimary}
          onEdit={openEditModal}
          onDelete={setPendingDelete}
        />
      ) : (
        <div className="rounded-3xl bg-[#FFFBEB] border-2 border-[#92400E] p-4 space-y-3">
          <h3 className="text-[19px] font-extrabold text-[#92400E]">Belum Ada Kontak Keluarga</h3>
          <p className="text-[16px] text-[#78350F]">
            Tambahkan nomor anak atau pendamping agar selalu siap ditelepon dengan 1 ketukan.
          </p>
          <AccessibleButton variant="primary" size="lg" isEkstra={isEkstra} onClick={openAddModal}>
            Tambah Kontak Utama Sekarang
          </AccessibleButton>
        </div>
      )}

      {/* ZONA 1B: Jalur Darurat Resmi 119 & BPJS 165 */}
      {urgentServicesSlot}

      {/* ZONA 2: Kontak Cadangan */}
      <div className="space-y-3">
        <div>
          <h2 className={`${isEkstra ? 'text-[22px]' : 'text-[19px]'} font-extrabold text-[#0F172A]`}>
            Kontak Cadangan ({secondaryContacts.length})
          </h2>
          <p className="text-[15px] text-[#334155]">
            Dihubungi apabila kontak utama sedang tidak menjawab.
          </p>
        </div>

        {manageMode ? (
          <div className="rounded-3xl bg-[#EFF6FF] border-2 border-[#0A56B3] p-4 space-y-3">
            <div className="space-y-1">
              <p className="text-[17px] font-extrabold text-[#0A56B3]">Mode Atur Kontak Aktif</p>
              <p className="text-[15px] text-[#1E293B]">
                Anda dapat memindahkan kontak ke Prioritas #1, mengubah nomor, atau menghapus
                kontak.
              </p>
            </div>
            <button
              type="button"
              onClick={() => {
                setManageMode(false);
              }}
              className="w-full min-h-[48px] rounded-2xl border-2 border-[#0A56B3] bg-[#FFFFFF] text-[#0A56B3] font-extrabold text-[16px] flex items-center justify-center gap-2 cursor-pointer"
            >
              <Check className="w-5 h-5" aria-hidden="true" />
              <span>Selesai Mengatur</span>
            </button>
          </div>
        ) : null}

        {secondaryContacts.length === 0 ? (
          <div className="rounded-3xl bg-[#FFFFFF] border border-[#CBD5E1] p-4 text-[16px] text-[#334155]">
            {orderedContacts.length === 0
              ? 'Belum ada kontak cadangan tersimpan.'
              : 'Baru ada 1 kontak utama. Anda atau pendamping dapat menambah kontak cadangan di bawah.'}
          </div>
        ) : (
          <div className="space-y-3">
            {secondaryContacts.map((contact) => (
              <ContactCard
                key={contact.id}
                contact={contact}
                isPrimaryHero={false}
                manageMode={manageMode}
                isEkstra={isEkstra}
                isJumbo={isJumbo}
                bodySize={bodySize}
                onRequestCall={handleRequestCall}
                onSetPrimary={handleSetPrimary}
                onEdit={openEditModal}
                onDelete={setPendingDelete}
              />
            ))}
          </div>
        )}
      </div>

      {/* ZONA 3: Pengaturan Daftar Kontak (Terpisah untuk Pendamping) */}
      <div className="rounded-3xl bg-[#FFFFFF] border border-[#CBD5E1] p-4 space-y-3 shadow-sm">
        <div className="space-y-1">
          <h3 className="text-[18px] font-extrabold text-[#0F172A]">Pengaturan Daftar Kontak</h3>
          <p className="text-[15px] text-[#334155]">
            Kelola daftar keluarga agar panggilan darurat tetap rapi dan bebas salah tekan.
          </p>
        </div>

        <button
          type="button"
          onClick={openAddModal}
          className="w-full min-h-[56px] px-4 py-2.5 rounded-2xl border-2 border-[#0A56B3] bg-[#EFF6FF] text-[#0A56B3] font-extrabold text-[16px] flex items-center justify-center gap-2 cursor-pointer"
        >
          <Plus className="w-5 h-5" aria-hidden="true" />
          <span>Tambah Kontak Keluarga</span>
        </button>

        {orderedContacts.length > 0 ? (
          <button
            type="button"
            onClick={() => {
              setManageMode((prev) => !prev);
            }}
            className={`w-full min-h-[56px] px-4 py-2.5 rounded-2xl border-2 font-extrabold text-[16px] flex items-center justify-center gap-2 cursor-pointer ${
              manageMode
                ? 'border-[#03543F] bg-[#ECFDF5] text-[#03543F]'
                : 'border-[#CBD5E1] bg-[#F8FAFC] text-[#0F172A]'
            }`}
          >
            {manageMode ? (
              <>
                <Check className="w-5 h-5" aria-hidden="true" />
                <span>Selesai Mengatur Kontak</span>
              </>
            ) : (
              <>
                <SlidersHorizontal className="w-5 h-5" aria-hidden="true" />
                <span>Atur / Ubah Kontak</span>
              </>
            )}
          </button>
        ) : null}
      </div>

      <ContactFormModal
        key={formKey}
        open={modalOpen}
        editingContact={editingContact}
        totalContacts={orderedContacts.length}
        isEkstra={isEkstra}
        isJumbo={isJumbo}
        onClose={() => {
          setModalOpen(false);
          setEditingContact(null);
        }}
        onSubmit={(payload) => {
          if (payload.id && editingContact) {
            onUpdate({
              id: payload.id,
              nama: payload.nama,
              hubungan: payload.hubungan,
              nomorHp: payload.nomorHp,
              utama: payload.utama,
            });
            setActionNotice(
              payload.utama
                ? `Kontak ${payload.nama} diperbarui dan ditempatkan paling atas.`
                : `Kontak ${payload.nama} diperbarui.`,
            );
          } else {
            onAdd({
              nama: payload.nama,
              hubungan: payload.hubungan,
              nomorHp: payload.nomorHp,
              utama: payload.utama,
            });
            setActionNotice(
              payload.utama
                ? `${payload.nama} disimpan sebagai Kontak Utama (#1) di paling atas.`
                : `Kontak ${payload.nama} disimpan.`,
            );
          }
          setModalOpen(false);
          setEditingContact(null);
        }}
      />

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
            setActionNotice(`Kontak ${pendingDelete.nama} dihapus.`);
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
