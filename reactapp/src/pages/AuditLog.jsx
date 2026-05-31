import { useState, useEffect } from "react";
import { base44 } from "@/api/base44Client";
import { FileText, Building2, Home, Camera, CheckCircle, XCircle, Plus, UserPlus } from "lucide-react";
import { format } from "date-fns";

const actionConfig = {
  project_created: { icon: Building2, color: "text-blue-400 bg-blue-500/10", label: "Project Created" },
  project_updated: { icon: Building2, color: "text-blue-400 bg-blue-500/10", label: "Project Updated" },
  apartment_created: { icon: Home, color: "text-orange-400 bg-orange-500/10", label: "Unit Added" },
  apartment_updated: { icon: Home, color: "text-orange-400 bg-orange-500/10", label: "Unit Updated" },
  status_update_posted: { icon: Plus, color: "text-purple-400 bg-purple-500/10", label: "Update Posted" },
  status_update_approved: { icon: CheckCircle, color: "text-green-400 bg-green-500/10", label: "Update Approved" },
  status_update_rejected: { icon: XCircle, color: "text-red-400 bg-red-500/10", label: "Update Rejected" },
  camera_added: { icon: Camera, color: "text-cyan-400 bg-cyan-500/10", label: "Camera Added" },
  camera_updated: { icon: Camera, color: "text-cyan-400 bg-cyan-500/10", label: "Camera Updated" },
  camera_removed: { icon: Camera, color: "text-red-400 bg-red-500/10", label: "Camera Removed" },
  user_invited: { icon: UserPlus, color: "text-yellow-400 bg-yellow-500/10", label: "User Invited" }
};

export default function AuditLog() {
  const [logs, setLogs] = useState([]);
  const [loading, setLoading] = useState(true);
  const [filterType, setFilterType] = useState("all");

  useEffect(() => {
    base44.entities.AuditLog.list("-created_date", 200).then(setLogs).finally(() => setLoading(false));
  }, []);

  const filtered = filterType === "all" ? logs : logs.filter((l) => l.action_type === filterType);

  return (
    <div className="p-4 lg:p-6 space-y-6">
      <div className="flex items-center justify-between flex-wrap gap-3">
        <div>
          <h1 className="text-2xl font-bold text-foreground">Audit Log</h1>
          <p className="text-muted-foreground text-sm mt-1">{filtered.length} events</p>
        </div>
        <select
          value={filterType}
          onChange={(e) => setFilterType(e.target.value)}
          className="bg-input border border-border text-foreground text-sm rounded-lg px-3 py-2"
        >
          <option value="all">All Actions</option>
          {Object.entries(actionConfig).map(([key, val]) => (
            <option key={key} value={key}>{val.label}</option>
          ))}
        </select>
      </div>

      {loading ? (
        <div className="space-y-3">
          {[...Array(8)].map((_, i) => <div key={i} className="glass-card rounded-xl h-16 animate-pulse" />)}
        </div>
      ) : filtered.length === 0 ? (
        <div className="glass-card rounded-xl p-12 text-center">
          <FileText className="w-12 h-12 text-muted-foreground mx-auto mb-4" />
          <p className="text-foreground font-medium">No audit logs yet</p>
          <p className="text-muted-foreground text-sm mt-1">Actions will appear here as users interact with the platform</p>
        </div>
      ) : (
        <div className="glass-card rounded-xl divide-y divide-border">
          {filtered.map((log, i) => {
            const config = actionConfig[log.action_type] || { icon: FileText, color: "text-slate-400 bg-slate-500/10", label: log.action_type };
            const Icon = config.icon;
            return (
              <div key={log.id || i} className="flex items-start gap-4 p-4 hover:bg-secondary/30 transition-colors">
                <div className={`w-9 h-9 rounded-lg flex items-center justify-center flex-shrink-0 ${config.color}`}>
                  <Icon className="w-4 h-4" />
                </div>
                <div className="flex-1 min-w-0">
                  <div className="flex items-center gap-2 flex-wrap">
                    <span className="text-sm font-medium text-foreground">{config.label}</span>
                    {log.entity_name && <span className="text-xs text-muted-foreground">· {log.entity_name}</span>}
                  </div>
                  {log.details && <p className="text-xs text-muted-foreground mt-0.5">{log.details}</p>}
                  <p className="text-xs text-muted-foreground/60 mt-1">
                    {log.user_name || log.user_email} {log.created_date ? `· ${format(new Date(log.created_date), "MMM d, yyyy HH:mm")}` : ""}
                  </p>
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}
