import type { ButtonHTMLAttributes, ReactNode } from 'react';

export type ButtonVariant =
  | 'primary'
  | 'emerald'
  | 'amber'
  | 'navy'
  | 'secondary'
  | 'danger'
  | 'danger-outline';
export type ButtonSize = 'lg' | 'xl';

interface AccessibleButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: ButtonVariant;
  size?: ButtonSize;
  isEkstra?: boolean;
  icon?: ReactNode;
  subtitle?: string;
  children: ReactNode;
}

const VARIANT_CLASSES: Record<ButtonVariant, string> = {
  primary:
    'bg-[#0A56B3] text-[#FFFFFF] border-2 border-[#08428A] hover:bg-[#08428A] active:bg-[#073672]',
  emerald:
    'bg-[#03543F] text-[#FFFFFF] border-2 border-[#023E2E] hover:bg-[#024735] active:bg-[#023829]',
  amber:
    'bg-[#B45309] text-[#FFFFFF] border-2 border-[#92400E] hover:bg-[#92400E] active:bg-[#78350F]',
  navy:
    'bg-[#0A4D8C] text-[#FFFFFF] border-2 border-[#073766] hover:bg-[#073766] active:bg-[#052B52]',
  secondary:
    'bg-[#FFFFFF] text-[#0F172A] border-2 border-[#94A3B8] hover:bg-[#F8FAFC] active:bg-[#E2E8F0]',
  danger:
    'bg-[#B91C1C] text-[#FFFFFF] border-2 border-[#991B1B] hover:bg-[#991B1B] active:bg-[#7F1D1D]',
  'danger-outline':
    'bg-[#FFFFFF] text-[#B91C1C] border-2 border-[#B91C1C] hover:bg-[#FEF2F2] active:bg-[#FEE2E2]',
};

export function AccessibleButton({
  variant = 'primary',
  size = 'lg',
  isEkstra = false,
  icon,
  subtitle,
  children,
  className = '',
  disabled = false,
  type = 'button',
  ...rest
}: AccessibleButtonProps) {
  const minHeight = size === 'xl' ? 'min-h-[64px]' : 'min-h-[56px]';
  const textSize = isEkstra ? 'text-[21px] leading-snug' : 'text-[18px] leading-snug';
  const disabledStyle = disabled
    ? 'opacity-50 cursor-not-allowed'
    : 'cursor-pointer active:translate-y-[1px] transition-transform';

  return (
    <button
      type={type}
      disabled={disabled}
      className={`w-full ${minHeight} px-5 py-3.5 rounded-2xl font-bold ${textSize} flex items-center justify-center gap-3 text-center shadow-sm focus-visible:outline-4 focus-visible:outline-offset-2 focus-visible:outline-[#0A56B3] ${VARIANT_CLASSES[variant]} ${disabledStyle} ${className}`}
      {...rest}
    >
      {icon ? <span className="shrink-0" aria-hidden="true">{icon}</span> : null}
      <span className={subtitle ? 'flex flex-col items-start text-left' : undefined}>
        <span>{children}</span>
        {subtitle ? (
          <span
            className={`block font-semibold mt-0.5 ${
              variant === 'secondary' || variant === 'danger-outline'
                ? 'text-[#334155]'
                : 'text-white/90'
            } ${isEkstra ? 'text-[16px]' : 'text-[14px]'}`}
          >
            {subtitle}
          </span>
        ) : null}
      </span>
    </button>
  );
}
