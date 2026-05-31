import { useState, useEffect } from "react";
import { Link } from "react-router-dom";
import { base44 } from "@/api/base44Client";
import { Plus, MapPin, Calendar, Building2, Pencil, Trash2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Dialog, DialogContent, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import StatusBadge from "@/components/StatusBadge";
import ProgressBar from "@/components/ProgressBar";
import { format } from "date-fns";

const emptyProject = {
  name: "",
  description: "",
  location_address: "",
  location_city: "",
  location_country: "",
  start_date: "",
  estimated_end_date: "",
  status: "planning",
  budget_total: "",
  budget_currency: "SAR",
  cover_image: ""
};

export default function Projects() {
  const [projects, setProjects] = useState([]);
  const [apartments, setApartments] = useState([]);
  const [loading, setLoading] = useState(true);
  const [dialogOpen, setDialogOpen] = useState(false);
  const [editing, setEditing] = useState(null);
  const [form, setForm] = useState(emptyProject);
  const [saving, setSaving] = useState(false);
  const [user, setUser] = useState(null);

  useEffect(() => {
    base44.auth.me().then(setUser).catch(() => {});
    loadData();
  }, []);

  const loadData = async () => {
    setLoading(true);
    const [p, a] = await Promise.all([
      base44.entities.Project.list("-created_date"),
      base44.entities.Apartment.list("-created_date")
    ]);
    setProjects(p);
    setApartments(a);
    setLoading(false);
  };

  const openNew = () => {
    setEditing(null);
    setForm(emptyProject);
    setDialogOpen(true);
  };

  const openEdit = (p) => {
    setEditing(p);
    setForm({ ...emptyProject, ...p });
    setDialogOpen(true);
  };

  const save = async () => {
    setSaving(true);
    const data = { ...form, budget_total: form.budget_total ? Number(form.budget_total) : undefined };
    if (editing) {
      await base44.entities.Project.update(editing.id, data);
    } else {
      await base44.entities.Project.create(data);
      await base44.entities.AuditLog.create({
        action_type: "project_created",
        user_email: user?.email || "",
        user_name: user?.full_name || "",
        entity_type: "Project",
        entity_name: form.name,
        details: `Project "${form.name}" created`
      });
    }
    setSaving(false);
    setDialogOpen(false);
    loadData();
  };

  const deleteProject = async (p) => {
    if (!confirm(`Delete "${p.name}"?`)) return;
    await base44.entities.Project.delete(p.id);
    loadData();
  };

  return (
    <div className="p-4 lg:p-6 space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-foreground">Projects</h1>
          <p className="text-muted-foreground text-sm mt-1">{projects.length} total projects</p>
        </div>
        {(user?.role === "admin" || user?.role === "manager" || !user?.role) && (
          <Button onClick={openNew} className="gap-2">
            <Plus className="w-4 h-4" /> New Project
          </Button>
        )}
      </div>

      {loading ? (
        <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">
          {[...Array(3)].map((_, i) => (
            <div key={i} className="glass-card rounded-xl h-48 animate-pulse" />
          ))}
        </div>
      ) : projects.length === 0 ? (
        <div className="glass-card rounded-xl p-12 text-center">
          <Building2 className="w-12 h-12 text-muted-foreground mx-auto mb-4" />
          <p className="text-foreground font-medium">No projects yet</p>
          <p className="text-muted-foreground text-sm mt-1">Create your first construction project</p>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">
          {projects.map((p) => {
            const units = apartments.filter((a) => a.project_id === p.id);
            const avg = units.length ? Math.round(units.reduce((s, a) => s + (a.progress || 0), 0) / units.length) : 0;
            return (
              <div key={p.id} className="glass-card rounded-xl overflow-hidden group">
                <div className="h-36 bg-gradient-card relative overflow-hidden">
                  {p.cover_image ? (
                    <img src={p.cover_image} alt={p.name} className="w-full h-full object-cover" />
                  ) : (
                    <div className="w-full h-full gradient-surface flex items-center justify-center">
                      <Building2 className="w-12 h-12 text-muted-foreground/30" />
                    </div>
                  )}
                  <div className="absolute inset-0 bg-gradient-to-t from-black/60 to-transparent" />
                  <div className="absolute bottom-3 left-3 right-3 flex items-end justify-between">
                    <StatusBadge status={p.status} />
                    {user?.role === "admin" && (
                      <div className="flex gap-1 opacity-0 group-hover:opacity-100 transition-opacity">
                        <button onClick={() => openEdit(p)} className="p-1.5 rounded-md bg-white/10 hover:bg-white/20 backdrop-blur-sm text-white">
                          <Pencil className="w-3 h-3" />
                        </button>
                        <button onClick={() => deleteProject(p)} className="p-1.5 rounded-md bg-red-500/20 hover:bg-red-500/40 backdrop-blur-sm text-red-300">
                          <Trash2 className="w-3 h-3" />
                        </button>
                      </div>
                    )}
                  </div>
                </div>
                <div className="p-4 space-y-3">
                  <div>
                    <h3 className="font-semibold text-foreground">{p.name}</h3>
                    {p.location_city && (
                      <p className="text-xs text-muted-foreground flex items-center gap-1 mt-1">
                        <MapPin className="w-3 h-3" /> {p.location_city}{p.location_country ? `, ${p.location_country}` : ""}
                      </p>
                    )}
                  </div>
                  <ProgressBar value={avg} size="sm" />
                  <div className="flex items-center justify-between">
                    <span className="text-xs text-muted-foreground">{units.length} units</span>
                    {p.estimated_end_date && (
                      <span className="text-xs text-muted-foreground flex items-center gap-1">
                        <Calendar className="w-3 h-3" />
                        {format(new Date(p.estimated_end_date), "MMM yyyy")}
                      </span>
                    )}
                  </div>
                  <Link to={`/projects/${p.id}`} className="block w-full text-center text-xs font-medium text-primary hover:text-primary/80 py-1.5 rounded-md border border-primary/20 hover:bg-primary/5 transition-colors">
                    View Details
                  </Link>
                </div>
              </div>
            );
          })}
        </div>
      )}

      <Dialog open={dialogOpen} onOpenChange={setDialogOpen}>
        <DialogContent className="max-w-lg max-h-[90vh] overflow-y-auto">
          <DialogHeader>
            <DialogTitle>{editing ? "Edit Project" : "New Project"}</DialogTitle>
          </DialogHeader>
          <div className="space-y-4">
            <div className="space-y-2">
              <Label>Project Name *</Label>
              <Input value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} placeholder="e.g. Luxury Tower A" />
            </div>
            <div className="space-y-2">
              <Label>Description</Label>
              <textarea value={form.description} onChange={(e) => setForm({ ...form, description: e.target.value })} className="w-full rounded-md bg-input border border-border px-3 py-2 text-sm text-foreground resize-none h-20" placeholder="Project description..." />
            </div>
            <div className="grid grid-cols-2 gap-3">
              <div className="space-y-2">
                <Label>City</Label>
                <Input value={form.location_city} onChange={(e) => setForm({ ...form, location_city: e.target.value })} placeholder="Riyadh" />
              </div>
              <div className="space-y-2">
                <Label>Country</Label>
                <Input value={form.location_country} onChange={(e) => setForm({ ...form, location_country: e.target.value })} placeholder="Saudi Arabia" />
              </div>
            </div>
            <div className="grid grid-cols-2 gap-3">
              <div className="space-y-2">
                <Label>Start Date</Label>
                <Input type="date" value={form.start_date} onChange={(e) => setForm({ ...form, start_date: e.target.value })} />
              </div>
              <div className="space-y-2">
                <Label>Est. End Date</Label>
                <Input type="date" value={form.estimated_end_date} onChange={(e) => setForm({ ...form, estimated_end_date: e.target.value })} />
              </div>
            </div>
            <div className="space-y-2">
              <Label>Status</Label>
              <Select value={form.status} onValueChange={(v) => setForm({ ...form, status: v })}>
                <SelectTrigger><SelectValue /></SelectTrigger>
                <SelectContent>
                  {["planning", "ongoing", "paused", "delayed", "completed"].map((s) => (
                    <SelectItem key={s} value={s} className="capitalize">{s}</SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
            <div className="space-y-2">
              <Label>Cover Image URL</Label>
              <Input value={form.cover_image} onChange={(e) => setForm({ ...form, cover_image: e.target.value })} placeholder="https://..." />
            </div>
            <div className="flex gap-3 pt-2">
              <Button variant="outline" className="flex-1" onClick={() => setDialogOpen(false)}>Cancel</Button>
              <Button className="flex-1" onClick={save} disabled={saving || !form.name}>
                {saving ? "Saving..." : "Save Project"}
              </Button>
            </div>
          </div>
        </DialogContent>
      </Dialog>
    </div>
  );
}
