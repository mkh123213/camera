import { cn } from "@/lib/utils";

export default function ProgressBar({ value = 0, className, showLabel = true, size = "md" }) {
  const heights = { sm: "h-1.5", md: "h-2", lg: "h-3" };
  const color = value >= 80 ? "#22C55E" : value >= 50 ? "#3B82F6" : value >= 25 ? "#F97316" : "#64748B";

  return (
    <div className={cn("w-full", className)}>
      <div className={cn("w-full rounded-full progress-bar-track overflow-hidden", heights[size])}>
        <div
          className="h-full rounded-full transition-all duration-500"
          style={{ width: `${Math.min(100, Math.max(0, value))}%`, backgroundColor: color }}
        />
      </div>
      {showLabel &&
      <p className="text-xs text-muted-foreground mt-1 text-right">{Math.round(value)}%</p>
      }
    </div>
  );
}
