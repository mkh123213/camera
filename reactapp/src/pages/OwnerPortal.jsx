import { useState, useEffect } from "react";
import { base44 } from "@/api/base44Client";
import { Home, Calendar, CheckCircle, Clock, Image } from "lucide-react";
import StatusBadge from "@/components/StatusBadge";
import ProgressBar from "@/components/ProgressBar";
import { format } from "date-fns";

const stages = ["not_started", "foundation", "structural", "mep", "finishing", "quality_assurance", "completed"];

export default function OwnerPortal() {
  const [user, setUser] = useState(null);
  const [apt, setApt] = useState(null);
  const [project, setProject] = useState(null);
  const [updates, setUpdates] = useState([]);
  const [loading, setLoading] = useState(true);
  const [selectedMedia, setSelectedMedia] = useState(null);

  useEffect(() => {
    loadData();
  }, []);

  const loadData = async () => {
    setLoading(true);
    const me = await base44.auth.me();
    setUser(me);

    const apts = await base44.entities.Apartment.filter({ owner_email: me.email });
    if (apts.length > 0) {
      const apartment = apts[0];
      setApt(apartment);

      const [projs, updates2] = await Promise.all([
        base44.entities.Project.filter({ id: apartment.project_id }),
        base44.entities.StatusUpdate.filter(
          { apartment_id: apartment.id, approval_status: "approved" },
          "-created_date"
        )
      ]);
      setProject(projs[0] || null);
      setUpdates(updates2);
    }
    setLoading(false);
  };

  const stageIndex = stages.indexOf(apt?.status || "not_started");

  if (loading)
    return (
      <div className="p-6 space-y-4">
        {[...Array(3)].map((_, i) => (
          <div key={i} className="glass-card rounded-xl h-32 animate-pulse" />
        ))}
      </div>
    );

  if (!apt)
    return (
      <div className="p-6 flex items-center justify-center min-h-64">
        <div className="text-center glass-card rounded-xl p-12 max-w-sm">
          <Home className="w-12 h-12 text-muted-foreground mx-auto mb-4" />
          <p className="font-medium text-foreground">No apartment linked</p>
          <p className="text-sm text-muted-foreground mt-2">
            Your apartment will appear here once it's linked by admin.
          </p>
        </div>
      </div>
    );

  return (
    <div className="p-4 lg:p-6 space-y-6">
      <div className="glass-card rounded-xl p-6">
        <div className="flex items-start justify-between flex-wrap gap-4">
          <div>
            <p className="text-muted-foreground text-sm">Welcome back,</p>
            <h1 className="text-2xl font-bold text-foreground mt-0.5">
              {user?.full_name || "Owner"}
            </h1>
            <p className="text-muted-foreground mt-1">
              {project?.name} · Unit {apt.unit_number} · Floor {apt.floor || "N/A"}
            </p>
          </div>
          <StatusBadge status={apt.status} />
        </div>
      </div>

      <div className="grid grid-cols-2 lg:grid-cols-3 gap-4">
        <div className="glass-card rounded-xl p-4">
          <p className="text-xs text-muted-foreground uppercase tracking-wider">Progress</p>
          <p className="text-3xl font-bold text-foreground mt-1">{apt.progress || 0}%</p>
          <ProgressBar value={apt.progress || 0} size="sm" showLabel={false} className="mt-2" />
        </div>

        <div className="glass-card rounded-xl p-4">
          <p className="text-xs text-muted-foreground uppercase tracking-wider">Current Stage</p>
          <StatusBadge status={apt.status} className="mt-2" />
        </div>

        {apt.estimated_completion_date && (
          <div className="glass-card rounded-xl p-4 col-span-2 lg:col-span-1">
            <p className="text-xs text-muted-foreground uppercase tracking-wider">Est. Completion</p>
            <p className="text-sm font-semibold text-foreground mt-1 flex items-center gap-1">
              <Calendar className="w-3.5 h-3.5" />
              {format(new Date(apt.estimated_completion_date), "MMMM yyyy")}
            </p>
          </div>
        )}
      </div>

      <div className="glass-card rounded-xl p-5">
        <h2 className="font-semibold text-foreground mb-5">Construction Stages</h2>
        <div className="relative">
          {stages
            .filter((s) => s !== "not_started")
            .map((stage, idx) => {
              const stageOrder = stages.indexOf(stage);
              const done = stageOrder < stageIndex + 1;
              const current = stageOrder === stageIndex;
              return (
                <div key={stage} className="flex items-start gap-3 mb-4 last:mb-0">
                  <div className="flex flex-col items-center flex-shrink-0">
                    <div
                      className={`w-7 h-7 rounded-full flex items-center justify-center border-2 ${
                        done ? "border-primary bg-primary" : current ? "border-accent bg-accent/20" : "border-border bg-background"
                      }`}
                    >
                      {done ? (
                        <CheckCircle className="w-3.5 h-3.5 text-white" />
                      ) : current ? (
                        <Clock className="w-3.5 h-3.5 text-accent" />
                      ) : (
                        <div className="w-2 h-2 rounded-full bg-border" />
                      )}
                    </div>
                    {idx < stages.length - 2 && <div className={`w-0.5 h-6 mt-1 ${done ? "bg-primary" : "bg-border"}`} />}
                  </div>
                  <div className="pt-0.5">
                    <p className={`text-sm font-medium capitalize ${done || current ? "text-foreground" : "text-muted-foreground"}`}>
                      {stage.replace("_", " ")}
                    </p>
                    {current && <p className="text-xs text-accent">In Progress</p>}
                  </div>
                </div>
              );
            })}
        </div>
      </div>

      <div className="glass-card rounded-xl p-5">
        <h2 className="font-semibold text-foreground mb-4">Progress Updates ({updates.length})</h2>
        {updates.length === 0 ? (
          <p className="text-muted-foreground text-sm text-center py-6">No approved updates yet. Check back soon!</p>
        ) : (
          <div className="space-y-4">
            {updates.map((u) => (
              <div key={u.id} className="border border-border rounded-xl p-4 space-y-3">
                <div className="flex items-start gap-3">
                  <div className="w-2 h-2 rounded-full bg-primary mt-2 flex-shrink-0" />
                  <div className="flex-1">
                    <p className="font-medium text-foreground">{u.title}</p>
                    <div className="flex items-center gap-2 mt-1">
                      <StatusBadge status={u.stage} />
                      <span className="text-xs text-muted-foreground">
                        {u.created_date ? format(new Date(u.created_date), "MMM d, yyyy") : ""}
                      </span>
                    </div>
                  </div>
                </div>
                {u.description && <p className="text-sm text-muted-foreground ml-5">{u.description}</p>}
                {u.media_urls?.length > 0 && (
                  <div className="flex flex-wrap gap-2 ml-5">
                    {u.media_urls.map((url, i) => (
                      <button
                        key={i}
                        onClick={() => setSelectedMedia(url)}
                        className="w-24 h-24 rounded-lg overflow-hidden border border-border hover:border-primary/40 transition-colors"
                      >
                        <img src={url} alt="" className="w-full h-full object-cover" onError={(e) => (e.target.style.display = "none")} />
                      </button>
                    ))}
                  </div>
                )}
              </div>
            ))}
          </div>
        )}
      </div>

      {selectedMedia && (
        <div className="fixed inset-0 z-50 bg-black/90 flex items-center justify-center p-4" onClick={() => setSelectedMedia(null)}>
          <img src={selectedMedia} alt="" className="max-w-full max-h-full rounded-xl object-contain" />
        </div>
      )}
    </div>
  );
}
