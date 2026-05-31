import { useState, useEffect } from "react";
import { useParams, Link } from "react-router-dom";
import { base44 } from "@/api/base44Client";
import { ArrowLeft, Plus, MapPin, Calendar } from "lucide-react";
import { Button } from "@/components/ui/button";
import StatusBadge from "@/components/StatusBadge";
import ProgressBar from "@/components/ProgressBar";
import ApartmentFormDialog from "@/components/ApartmentFormDialog";
import { format } from "date-fns";

export default function ProjectDetail() {
  const { id } = useParams();
  const [project, setProject] = useState(null);
  const [apartments, setApartments] = useState([]);
  const [projects, setProjects] = useState([]);
  const [loading, setLoading] = useState(true);
  const [dialogOpen, setDialogOpen] = useState(false);
  const [user, setUser] = useState(null);

  useEffect(() => {
    base44.auth.me().then(setUser).catch(() => {});
    loadData();
  }, [id]);

  const loadData = async () => {
    setLoading(true);
    const [projs, apts] = await Promise.all([
      base44.entities.Project.list("-created_date"),
      base44.entities.Apartment.filter({ project_id: id })
    ]);
    const proj = projs.find((p) => p.id === id);
    setProject(proj || null);
    setProjects(projs);
    setApartments(apts);
    setLoading(false);
  };

  if (loading) return <div className="p-6"><div className="glass-card rounded-xl h-64 animate-pulse" /></div>;
  if (!project) return <div className="p-6 text-center"><p className="text-muted-foreground">Project not found</p></div>;

  const avg = apartments.length ? Math.round(apartments.reduce((s, a) => s + (a.progress || 0), 0) / apartments.length) : 0;

  return (
    <div className="p-4 lg:p-6 space-y-6">
      <div className="flex items-center gap-3">
        <Link to="/projects" className="p-2 rounded-lg hover:bg-secondary text-muted-foreground hover:text-foreground">
          <ArrowLeft className="w-4 h-4" />
        </Link>
        <div className="flex-1">
          <h1 className="text-2xl font-bold text-foreground">{project.name}</h1>
          <p className="text-muted-foreground text-sm flex items-center gap-1 mt-1">
            <MapPin className="w-3 h-3" /> {project.location_city}{project.location_country ? `, ${project.location_country}` : ""}
          </p>
        </div>
        <StatusBadge status={project.status} />
      </div>

      {project.cover_image && (
        <div className="h-48 rounded-xl overflow-hidden">
          <img src={project.cover_image} alt={project.name} className="w-full h-full object-cover" />
        </div>
      )}

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <div className="glass-card rounded-xl p-4">
          <p className="text-xs text-muted-foreground uppercase tracking-wider">Start Date</p>
          <p className="text-sm font-semibold text-foreground mt-1">
            {project.start_date ? format(new Date(project.start_date), "MMM d, yyyy") : "N/A"}
          </p>
        </div>
        <div className="glass-card rounded-xl p-4">
          <p className="text-xs text-muted-foreground uppercase tracking-wider">Est. End</p>
          <p className="text-sm font-semibold text-foreground mt-1">
            {project.estimated_end_date ? format(new Date(project.estimated_end_date), "MMM d, yyyy") : "N/A"}
          </p>
        </div>
        <div className="glass-card rounded-xl p-4">
          <p className="text-xs text-muted-foreground uppercase tracking-wider">Units</p>
          <p className="text-2xl font-bold text-foreground mt-1">{apartments.length}</p>
        </div>
        <div className="glass-card rounded-xl p-4">
          <p className="text-xs text-muted-foreground uppercase tracking-wider">Avg Progress</p>
          <p className="text-2xl font-bold text-foreground mt-1">{avg}%</p>
        </div>
      </div>

      {project.description && (
        <div className="glass-card rounded-xl p-5">
          <p className="text-sm text-muted-foreground">{project.description}</p>
        </div>
      )}

      <div className="glass-card rounded-xl p-5">
        <div className="flex items-center justify-between mb-4">
          <h2 className="font-semibold text-foreground">Apartment Units ({apartments.length})</h2>
          <Button size="sm" onClick={() => setDialogOpen(true)} className="gap-2">
            <Plus className="w-3 h-3" /> Add Unit
          </Button>
        </div>
        {apartments.length === 0 ? (
          <p className="text-muted-foreground text-sm text-center py-6">No units added yet</p>
        ) : (
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            {apartments.map((apt) => (
              <Link key={apt.id} to={`/apartments/${apt.id}`} className="flex items-center gap-3 p-3 rounded-lg border border-border hover:border-primary/30 hover:bg-secondary/30 transition-all">
                <div className="w-10 h-10 rounded-lg bg-primary/10 flex items-center justify-center text-xs font-bold text-primary">
                  {apt.unit_number}
                </div>
                <div className="flex-1 min-w-0">
                  <div className="flex items-center justify-between">
                    <p className="text-sm font-medium text-foreground">Unit {apt.unit_number}</p>
                    <StatusBadge status={apt.status} />
                  </div>
                  <ProgressBar value={apt.progress || 0} size="sm" showLabel={false} className="mt-1.5" />
                </div>
              </Link>
            ))}
          </div>
        )}
      </div>

      <ApartmentFormDialog
        open={dialogOpen}
        onClose={() => setDialogOpen(false)}
        onSaved={loadData}
        projects={projects}
        editing={{ project_id: id }}
      />
    </div>
  );
}
