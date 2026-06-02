import { cn } from "@/lib/utils";

export default function StatCard({ icon: Icon, label, value, sub, color = "blue", trend }) {
  const colorMap = {
    blue: "text-primary bg-primary/10",
    orange: "text-accent bg-accent/10",
    green: "text-bt-success bg-bt-success/10",
    yellow: "text-bt-warning bg-bt-warning/10",
    red: "text-bt-error bg-bt-error/10"
  };

  return (
    <div className="glass-card rounded-xl p-5 flex items-start gap-4">
      <div className={cn("w-11 h-11 rounded-lg flex items-center justify-center flex-shrink-0", colorMap[color])}>
        <Icon className="w-5 h-5" />
      </div>
      <div className="flex-1 min-w-0">
        <p className="text-muted-foreground text-xs font-medium uppercase tracking-wider">{label}</p>
        <p className="text-2xl font-bold text-foreground mt-0.5">{value}</p>
        {sub && <p className="text-xs text-muted-foreground mt-1">{sub}</p>}
      </div>
    </div>
  );
}
