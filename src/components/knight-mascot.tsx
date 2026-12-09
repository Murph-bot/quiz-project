import { knightMascot } from "@/assets/knight";

type KnightMascotProps = {
  alt: string;
  className?: string;
};

export function KnightMascot({ alt, className }: KnightMascotProps) {
  return (
    <picture>
      <source srcSet={knightMascot.webp} type="image/webp" />
      <img src={knightMascot.png} alt={alt} className={className} width={1254} height={1254} />
    </picture>
  );
}