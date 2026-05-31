import { cn } from "@/lib/utils";

const statusConfig = {
  planning: { label: "Planning", className: "bg-blue-500/15 text-blue-400 border-blue-500/20" },
  ongoing: { label: "Ongoing", className: "bg-green-500/15 text-green-400 border-green-500/20" },
  paused: { label: "Paused", className: "bg-yellow-500/15 text-yellow-400 border-yellow-500/20" },
  delayed: { label: "Delayed", className: "bg-red-500/15 text-red-400 border-red-500/20" },
  completed: { label: "Completed", className: "bg-emerald-500/15 text-emerald-400 border-emerald-500/20" },
  not_started: { label: "Not Started", className: "bg-slate-500/15 text-slate-400 border-slate-500/20" },
  foundation: { label: "Foundation", className: "bg-amber-500/15 text-amber-400 border-amber-500/20" },
  structural: { label: "Structural", className: "bg-orange-500/15 text-orange-400 border-orange-500/20" },
  mep: { label: "MEP", className: "bg-purple-500/15 text-purple-400 border-purple-500/20" },
  finishing: { label: "Finishing", className: "bg-blue-500/15 text-blue-400 border-blue-500/20" },
  quality_assurance: { label: "QA", className: "bg-cyan-500/15 text-cyan-400 border-cyan-500/20" },
  pending: { label: "Pending", className: "bg-yellow-500/15 text-yellow-400 border-yellow-500/20" },
  approved: { label: "Approved", className: "bg-green-500/15 text-green-400 border-green-500/20" },
  rejected: { label: "Rejected", className: "bg-red-500/15 text-red-400 border-red-500/20" }
};

export default function StatusBadge({ status, className }) {
  const config = statusConfig[status] || { label: status, className: "bg-slate-500/15 text-slate-400 border-slate-500/20" };
  return (
    <span
      className={cn(
        "inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium border",
        config.className,
        className
      )}
    >
      {config.label}
    </span>
  );
}
