import { useState, useEffect } from "react";
import { Link } from "react-router-dom";
import { base44 } from "@/api/base44Client";
import { Building2, Home, Clock, CheckCircle, AlertCircle, TrendingUp } from "lucide-react";
import StatCard from "@/components/StatCard";
import StatusBadge from "@/components/StatusBadge";
import ProgressBar from "@/components/ProgressBar";
import { format } from "date-fns";

export default function Dashboard() {
  const [projects, setProjects] = useState([]);
  const [apartments, setApartments] = useState([]);
  const [updates, setUpdates] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    Promise.all([
      base44.entities.Project.list("-created_date", 50),
      base44.entities.Apartment.list("-created_date", 50),
      base44.entities.StatusUpdate.list("-created_date", 10)
    ]).then(([p, a, u]) => {
      setProjects(p);
      setApartments(a);
      setUpdates(u);
    }).finally(() => setLoading(false));
  }, []);

  const pending = updates.filter((u) => u.approval_status === "pending");
  const avgProgress = apartments.length
    ? Math.round(apartments.reduce((s, a) => s + (a.progress || 0), 0) / apartments.length)
    : 0;

  return (
    <div className="p-4 lg:p-6 space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-foreground">Dashboard</h1>
        <p className="text-muted-foreground text-sm mt-1">Overview of all construction projects</p>
      </div>

      {loading ? (
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
          {[...Array(4)].map((_, i) => (
            <div key={i} className="glass-card rounded-xl p-5 h-24 animate-pulse" />
          ))}
        </div>
      ) : (
        <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
          <StatCard icon={Building2} label="Projects" value={projects.length} sub={`${projects.filter((p) => p.status === "ongoing").length} ongoing`} color="blue" />
          <StatCard icon={Home} label="Apartments" value={apartments.length} sub="Total units" color="orange" />
          <StatCard icon={Clock} label="Pending" value={pending.length} sub="Awaiting approval" color="yellow" />
          <StatCard icon={TrendingUp} label="Avg Progress" value={`${avgProgress}%`} sub="Across all units" color="green" />
        </div>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="glass-card rounded-xl p-5">
          <div className="flex items-center justify-between mb-4">
            <h2 className="font-semibold text-foreground">Recent Updates</h2>
            <Link to="/apartments" className="text-xs text-primary hover:underline">View all</Link>
          </div>
          {updates.length === 0 ? (
            <p className="text-muted-foreground text-sm text-center py-6">No updates yet</p>
          ) : (
            <div className="space-y-3">
              {updates.slice(0, 5).map((u) => (
                <div key={u.id} className="flex items-start gap-3 p-3 rounded-lg bg-secondary/50">
                  <div className="w-2 h-2 rounded-full bg-primary mt-1.5 flex-shrink-0" />
                  <div className="flex-1 min-w-0">
                    <p className="text-sm font-medium text-foreground truncate">{u.title}</p>
                    <div className="flex items-center gap-2 mt-1">
                      <StatusBadge status={u.approval_status} />
                      <span className="text-xs text-muted-foreground">
                        {u.created_date ? format(new Date(u.created_date), "MMM d") : ""}
                      </span>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>

        <div className="glass-card rounded-xl p-5">
          <div className="flex items-center justify-between mb-4">
            <h2 className="font-semibold text-foreground">Projects</h2>
            <Link to="/projects" className="text-xs text-primary hover:underline">Manage</Link>
          </div>
          {projects.length === 0 ? (
            <p className="text-muted-foreground text-sm text-center py-6">No projects yet</p>
          ) : (
            <div className="space-y-4">
              {projects.slice(0, 5).map((p) => {
                const projectApts = apartments.filter((a) => a.project_id === p.id);
                const avg = projectApts.length
                  ? Math.round(projectApts.reduce((s, a) => s + (a.progress || 0), 0) / projectApts.length)
                  : 0;
                return (
                  <div key={p.id} className="space-y-2">
                    <div className="flex items-center justify-between">
                      <div>
                        <p className="text-sm font-medium text-foreground">{p.name}</p>
                        <p className="text-xs text-muted-foreground">
                          {p.location_city} · {projectApts.length} units
                        </p>
                      </div>
                      <StatusBadge status={p.status} />
                    </div>
                    <ProgressBar value={avg} size="sm" />
                  </div>
                );
              })}
            </div>
          )}
        </div>
      </div>

      {pending.length > 0 && (
        <div className="glass-card rounded-xl p-5">
          <h2 className="font-semibold text-foreground mb-4 flex items-center gap-2">
            <AlertCircle className="w-4 h-4 text-bt-warning" />
            Pending Approvals ({pending.length})
          </h2>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
            {pending.map((u) => (
              <div key={u.id} className="flex items-start gap-3 p-3 rounded-lg border border-bt-warning/20 bg-bt-warning/5">
                <div className="flex-1 min-w-0">
                  <p className="text-sm font-medium text-foreground">{u.title}</p>
                  <p className="text-xs text-muted-foreground mt-0.5 capitalize">
                    {u.stage?.replace("_", " ")}
                  </p>
                </div>
                <Link to={`/apartments/${u.apartment_id}`} className="text-xs text-primary hover:underline flex-shrink-0">
                  Review
                </Link>
              </div>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}
