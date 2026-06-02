import { useState, useEffect } from "react";
import { Link } from "react-router-dom";
import { base44 } from "@/api/base44Client";
import { Plus, Home, Filter, Search } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import StatusBadge from "@/components/StatusBadge";
import ProgressBar from "@/components/ProgressBar";
import ApartmentFormDialog from "@/components/ApartmentFormDialog";

export default function Apartments() {
  const [apartments, setApartments] = useState([]);
  const [projects, setProjects] = useState([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState("");
  const [filterProject, setFilterProject] = useState("all");
  const [filterStatus, setFilterStatus] = useState("all");
  const [dialogOpen, setDialogOpen] = useState(false);
  const [user, setUser] = useState(null);

  useEffect(() => {
    base44.auth.me().then(setUser).catch(() => {});
    loadData();
  }, []);

  const loadData = async () => {
    setLoading(true);
    const [a, p] = await Promise.all([
      base44.entities.Apartment.list("-created_date"),
      base44.entities.Project.list("-created_date")
    ]);
    setApartments(a);
    setProjects(p);
    setLoading(false);
  };

  const filtered = apartments.filter((a) => {
    const matchSearch = !search || a.unit_number?.toLowerCase().includes(search.toLowerCase()) ||
      a.owner_name?.toLowerCase().includes(search.toLowerCase());
    const matchProject = filterProject === "all" || a.project_id === filterProject;
    const matchStatus = filterStatus === "all" || a.status === filterStatus;
    return matchSearch && matchProject && matchStatus;
  });

  const getProjectName = (id) => projects.find((p) => p.id === id)?.name || "Unknown";

  const stages = ["not_started", "foundation", "structural", "mep", "finishing", "quality_assurance", "completed"];

  return (
    <div className="p-4 lg:p-6 space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-foreground">Apartments</h1>
          <p className="text-muted-foreground text-sm mt-1">{apartments.length} total units</p>
        </div>
        {(user?.role === "admin" || user?.role === "manager" || !user?.role) && (
          <Button onClick={() => setDialogOpen(true)} className="gap-2">
            <Plus className="w-4 h-4" /> Add Unit
          </Button>
        )}
      </div>

      <div className="flex flex-wrap gap-3">
        <div className="relative flex-1 min-w-48">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
          <Input
            className="pl-9"
            placeholder="Search units or owners..."
            value={search}
            onChange={(e) => setSearch(e.target.value)}
          />
        </div>
        <Select value={filterProject} onValueChange={setFilterProject}>
          <SelectTrigger className="w-44">
            <SelectValue placeholder="All Projects" />
          </SelectTrigger>
          <SelectContent>
            <SelectItem value="all">All Projects</SelectItem>
            {projects.map((p) => (
              <SelectItem key={p.id} value={p.id}>{p.name}</SelectItem>
            ))}
          </SelectContent>
        </Select>
        <Select value={filterStatus} onValueChange={setFilterStatus}>
          <SelectTrigger className="w-44">
            <SelectValue placeholder="All Stages" />
          </SelectTrigger>
          <SelectContent>
            <SelectItem value="all">All Stages</SelectItem>
            {stages.map((s) => (
              <SelectItem key={s} value={s} className="capitalize">{s.replace("_", " ")}</SelectItem>
            ))}
          </SelectContent>
        </Select>
      </div>

      {loading ? (
        <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-3 gap-4">
          {[...Array(6)].map((_, i) => (
            <div key={i} className="glass-card rounded-xl h-40 animate-pulse" />
          ))}
        </div>
      ) : filtered.length === 0 ? (
        <div className="glass-card rounded-xl p-12 text-center">
          <Home className="w-12 h-12 text-muted-foreground mx-auto mb-4" />
          <p className="text-foreground font-medium">No apartments found</p>
          <p className="text-muted-foreground text-sm mt-1">Try adjusting your filters or add a new unit</p>
        </div>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-3 gap-4">
          {filtered.map((apt) => (
            <Link key={apt.id} to={`/apartments/${apt.id}`} className="glass-card rounded-xl p-5 space-y-4 hover:border-primary/30 transition-all duration-200 hover:-translate-y-0.5">
              <div className="flex items-start justify-between">
                <div>
                  <div className="flex items-center gap-2">
                    <div className="w-8 h-8 rounded-lg bg-primary/15 flex items-center justify-center">
                      <Home className="w-4 h-4 text-primary" />
                    </div>
                    <div>
                      <p className="font-semibold text-foreground">Unit {apt.unit_number}</p>
                      <p className="text-xs text-muted-foreground">Floor {apt.floor || "N/A"}</p>
                    </div>
                  </div>
                </div>
                <StatusBadge status={apt.status} />
              </div>
              <div>
                <p className="text-xs text-muted-foreground">{getProjectName(apt.project_id)}</p>
                {apt.owner_name && <p className="text-sm text-foreground mt-0.5">{apt.owner_name}</p>}
              </div>
              <ProgressBar value={apt.progress || 0} size="sm" />
            </Link>
          ))}
        </div>
      )}

      <ApartmentFormDialog
        open={dialogOpen}
        onClose={() => setDialogOpen(false)}
        onSaved={loadData}
        projects={projects}
      />
    </div>
  );
}
