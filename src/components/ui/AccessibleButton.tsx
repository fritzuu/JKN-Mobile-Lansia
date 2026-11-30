import type { ButtonHTMLAttributes, ReactNode } from 'react';

export type ButtonVariant = 'primary' | 'navy' | 'secondary' | 'danger' | 'danger-outline';
export type ButtonSize = 'lg' | 'xl';

interface AccessibleButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: ButtonVariant;
  size?: ButtonSize;
  isEkstra?: boolean;
  icon?: ReactNode;
  children: ReactNode;
}

const VARIANT_CLASSES: Record<ButtonVariant, string> = {
  primary:
    'bg-[#03543F] text-white border-2 border-[#023E2E] hover:bg-[#024735] active:bg-[#023829]',
  navy:
    'bg-[#0A4D8C] text-white border-2 border-[#073766] hover:bg-[#083F74] active:bg-[#06325C]',
  secondary:
    'bg-white text-[#0F172A] border-2 border-[#0F172A] hover:bg-[#F1F5F9] active:bg-[#E2E8F0]',
  danger:
    'bg-[#991B1B] text-white border-2 border-[#7F1D1D] hover:bg-[#7F1D1D] active:bg-[#661414]',
  'danger-outline':
    'bg-white text-[#991B1B] border-2 border-[#991B1B] hover:bg-[#FEF2F2] active:bg-[#FEE2E2]',
};

export function AccessibleButton({
  variant = 'primary',
  size = 'lg',
  isEkstra = false,
  icon,
  children,
  className = '',
  disabled = false,
  type = 'button',
  ...rest
}: AccessibleButtonProps) {
  const minHeight = size === 'xl' ? 'min-h-[64px]' : 'min-h-[56px]';
  const textSize = isEkstra ? 'text-[22px] leading-snug' : 'text-[19px] leading-snug';
  const disabledStyle = disabled
    ? 'opacity-50 cursor-not-allowed'
    : 'cursor-pointer active:scale-[0.99] transition-transform';

  return (
    <button
      type={type}
      disabled={disabled}
      className={`w-full ${minHeight} px-5 py-3.5 rounded-2xl font-bold ${textSize} flex items-center justify-center gap-3 text-center shadow-sm focus-visible:outline-4 focus-visible:outline-offset-2 focus-visible:outline-[#0A4D8C] ${VARIANT_CLASSES[variant]} ${disabledStyle} ${className}`}
      {...rest}
    >
      {icon ? <span className="shrink-0" aria-hidden="true">{icon}</span> : null}
      <span>{children}</span>
    </button>
  );
}
