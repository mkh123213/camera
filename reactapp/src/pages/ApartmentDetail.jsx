import { useState, useEffect } from "react";
import { useParams, Link } from "react-router-dom";
import { base44 } from "@/api/base44Client";
import { ArrowLeft, Plus, CheckCircle, XCircle, Clock, Home, Camera, Image } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Dialog, DialogContent, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Textarea } from "@/components/ui/textarea";
import StatusBadge from "@/components/StatusBadge";
import ProgressBar from "@/components/ProgressBar";
import ApartmentFormDialog from "@/components/ApartmentFormDialog";
import { format } from "date-fns";

export default function ApartmentDetail() {
  const { id } = useParams();
  const [apt, setApt] = useState(null);
  const [project, setProject] = useState(null);
  const [updates, setUpdates] = useState([]);
  const [projects, setProjects] = useState([]);
  const [loading, setLoading] = useState(true);
  const [user, setUser] = useState(null);
  const [editOpen, setEditOpen] = useState(false);
  const [updateDialogOpen, setUpdateDialogOpen] = useState(false);
  const [updateForm, setUpdateForm] = useState({ title: "", description: "", stage: "foundation", media_urls: [] });
  const [mediaInput, setMediaInput] = useState("");
  const [saving, setSaving] = useState(false);
  const [selectedMedia, setSelectedMedia] = useState(null);

  useEffect(() => {
    base44.auth.me().then(setUser).catch(() => {});
    loadData();
  }, [id]);

  const loadData = async () => {
    setLoading(true);
    const [a, u, p] = await Promise.all([
      base44.entities.Apartment.filter({ id }),
      base44.entities.StatusUpdate.filter({ apartment_id: id }, "-created_date"),
      base44.entities.Project.list("-created_date")
    ]);
    const apartment = a[0];
    setApt(apartment);
    setUpdates(u);
    setProjects(p);
    if (apartment?.project_id) {
      const proj = p.find((pp) => pp.id === apartment.project_id);
      setProject(proj || null);
    }
    setLoading(false);
  };

  const submitUpdate = async () => {
    setSaving(true);
    await base44.entities.StatusUpdate.create({
      ...updateForm,
      apartment_id: id,
      project_id: apt?.project_id,
      posted_by: user?.email,
      posted_by_name: user?.full_name,
      approval_status: "pending"
    });
    await base44.entities.AuditLog.create({
      action_type: "status_update_posted",
      user_email: user?.email || "",
      user_name: user?.full_name || "",
      entity_type: "StatusUpdate",
      entity_name: updateForm.title,
      details: `Update posted for unit ${apt?.unit_number}`
    });
    setSaving(false);
    setUpdateDialogOpen(false);
    setUpdateForm({ title: "", description: "", stage: "foundation", media_urls: [] });
    loadData();
  };

  const approveUpdate = async (u) => {
    await base44.entities.StatusUpdate.update(u.id, {
      approval_status: "approved",
      approved_by: user?.email,
      approved_at: new Date().toISOString()
    });
    await base44.entities.AuditLog.create({
      action_type: "status_update_approved",
      user_email: user?.email || "",
      user_name: user?.full_name || "",
      entity_type: "StatusUpdate",
      entity_name: u.title,
      details: `Update approved for unit ${apt?.unit_number}`
    });
    loadData();
  };

  const rejectUpdate = async (u) => {
    const reason = prompt("Rejection reason (optional):");
    await base44.entities.StatusUpdate.update(u.id, {
      approval_status: "rejected",
      approved_by: user?.email,
      approved_at: new Date().toISOString(),
      rejection_reason: reason || ""
    });
    await base44.entities.AuditLog.create({
      action_type: "status_update_rejected",
      user_email: user?.email || "",
      user_name: user?.full_name || "",
      entity_type: "StatusUpdate",
      entity_name: u.title
    });
    loadData();
  };

  if (loading) return (
    <div className="p-6">
      <div className="glass-card rounded-xl h-64 animate-pulse" />
    </div>
  );

  if (!apt) return (
    <div className="p-6 text-center">
      <p className="text-muted-foreground">Apartment not found</p>
      <Link to="/apartments" className="text-primary hover:underline text-sm mt-2 block">Back</Link>
    </div>
  );

  const isAdmin = user?.role === "admin" || !user?.role;

  return (
    <div className="p-4 lg:p-6 space-y-6">
      <div className="flex items-center gap-3">
        <Link to="/apartments" className="p-2 rounded-lg hover:bg-secondary text-muted-foreground hover:text-foreground transition-colors">
          <ArrowLeft className="w-4 h-4" />
        </Link>
        <div className="flex-1">
          <h1 className="text-2xl font-bold text-foreground">Unit {apt.unit_number}</h1>
          <p className="text-muted-foreground text-sm">{project?.name || "Unknown Project"} · Floor {apt.floor || "N/A"}</p>
        </div>
        <div className="flex gap-2">
          <Button variant="outline" size="sm" onClick={() => setEditOpen(true)}>Edit</Button>
          {user?.role !== "owner" &&
          <Button size="sm" className="gap-2" onClick={() => setUpdateDialogOpen(true)}>
            <Plus className="w-3 h-3" /> Add Update
          </Button>
          }
        </div>
      </div>

      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <div className="glass-card rounded-xl p-4 text-center">
          <p className="text-xs text-muted-foreground uppercase tracking-wider">Stage</p>
          <StatusBadge status={apt.status} className="mt-2" />
        </div>
        <div className="glass-card rounded-xl p-4 text-center">
          <p className="text-xs text-muted-foreground uppercase tracking-wider">Progress</p>
          <p className="text-2xl font-bold text-foreground mt-1">{apt.progress || 0}%</p>
        </div>
        <div className="glass-card rounded-xl p-4 text-center">
          <p className="text-xs text-muted-foreground uppercase tracking-wider">Type</p>
          <p className="text-sm font-semibold text-foreground mt-1 uppercase">{apt.apartment_type || "N/A"}</p>
        </div>
        <div className="glass-card rounded-xl p-4 text-center">
          <p className="text-xs text-muted-foreground uppercase tracking-wider">Area</p>
          <p className="text-sm font-semibold text-foreground mt-1">{apt.total_area ? `${apt.total_area} m²` : "N/A"}</p>
        </div>
      </div>

      <div className="glass-card rounded-xl p-5">
        <h3 className="font-semibold text-foreground mb-3">Construction Progress</h3>
        <ProgressBar value={apt.progress || 0} size="lg" />
        {apt.owner_name &&
        <div className="mt-4 pt-4 border-t border-border">
          <p className="text-xs text-muted-foreground uppercase tracking-wider mb-2">Owner</p>
          <p className="text-sm font-medium text-foreground">{apt.owner_name}</p>
          {apt.owner_email && <p className="text-xs text-muted-foreground">{apt.owner_email}</p>}
          {apt.owner_phone && <p className="text-xs text-muted-foreground">{apt.owner_phone}</p>}
        </div>
        }
      </div>

      <div className="glass-card rounded-xl p-5">
        <h3 className="font-semibold text-foreground mb-4">Status Updates ({updates.length})</h3>
        {updates.length === 0 ?
        <p className="text-muted-foreground text-sm text-center py-6">No updates posted yet</p> :
        <div className="space-y-4">
          {updates.map((u) =>
          <div key={u.id} className="border border-border rounded-xl p-4 space-y-3">
            <div className="flex items-start justify-between gap-3">
              <div>
                <p className="font-medium text-foreground">{u.title}</p>
                <div className="flex items-center gap-2 mt-1">
                  <StatusBadge status={u.approval_status} />
                  <StatusBadge status={u.stage} />
                  <span className="text-xs text-muted-foreground">
                    {u.created_date ? format(new Date(u.created_date), "MMM d, yyyy") : ""}
                  </span>
                </div>
              </div>
              {isAdmin && u.approval_status === "pending" &&
              <div className="flex gap-2 flex-shrink-0">
                <button onClick={() => approveUpdate(u)} className="p-1.5 rounded-md bg-green-500/10 text-green-400 hover:bg-green-500/20 transition-colors">
                  <CheckCircle className="w-4 h-4" />
                </button>
                <button onClick={() => rejectUpdate(u)} className="p-1.5 rounded-md bg-red-500/10 text-red-400 hover:bg-red-500/20 transition-colors">
                  <XCircle className="w-4 h-4" />
                </button>
              </div>
              }
            </div>
            {u.description && <p className="text-sm text-muted-foreground">{u.description}</p>}
            {u.rejection_reason && <p className="text-xs text-red-400 bg-red-500/10 rounded-md px-3 py-2">Rejection reason: {u.rejection_reason}</p>}
            {u.media_urls?.length > 0 &&
            <div className="flex flex-wrap gap-2">
              {u.media_urls.map((url, i) =>
              <button key={i} onClick={() => setSelectedMedia(url)} className="w-20 h-20 rounded-lg overflow-hidden border border-border hover:border-primary/40 transition-colors">
                <img src={url} alt="" className="w-full h-full object-cover" onError={(e) => e.target.style.display = "none"} />
              </button>
              )}
            </div>
            }
            {u.posted_by_name && <p className="text-xs text-muted-foreground">Posted by {u.posted_by_name}</p>}
          </div>
          )}
        </div>
        }
      </div>

      <ApartmentFormDialog open={editOpen} onClose={() => setEditOpen(false)} onSaved={loadData} projects={projects} editing={apt} />

      <Dialog open={updateDialogOpen} onOpenChange={setUpdateDialogOpen}>
        <DialogContent className="max-w-md">
          <DialogHeader><DialogTitle>Post Status Update</DialogTitle></DialogHeader>
          <div className="space-y-4">
            <div className="space-y-2">
              <Label>Title *</Label>
              <Input value={updateForm.title} onChange={(e) => setUpdateForm({ ...updateForm, title: e.target.value })} placeholder="e.g. Foundation complete" />
            </div>
            <div className="space-y-2">
              <Label>Stage</Label>
              <Select value={updateForm.stage} onValueChange={(v) => setUpdateForm({ ...updateForm, stage: v })}>
                <SelectTrigger><SelectValue /></SelectTrigger>
                <SelectContent>
                  {["foundation", "structural", "mep", "finishing", "quality_assurance"].map((s) =>
                  <SelectItem key={s} value={s} className="capitalize">{s.replace("_", " ")}</SelectItem>
                  )}
                </SelectContent>
              </Select>
            </div>
            <div className="space-y-2">
              <Label>Description</Label>
              <Textarea value={updateForm.description} onChange={(e) => setUpdateForm({ ...updateForm, description: e.target.value })} placeholder="Describe what was done..." className="h-24 resize-none" />
            </div>
            <div className="space-y-2">
              <Label>Photo/Video URLs</Label>
              <div className="flex gap-2">
                <Input value={mediaInput} onChange={(e) => setMediaInput(e.target.value)} placeholder="https://..." />
                <Button variant="outline" size="sm" onClick={() => {
                  if (mediaInput.trim()) {
                    setUpdateForm({ ...updateForm, media_urls: [...(updateForm.media_urls || []), mediaInput.trim()] });
                    setMediaInput("");
                  }
                }}>Add</Button>
              </div>
              {updateForm.media_urls?.map((u, i) =>
              <div key={i} className="flex items-center gap-2 text-xs">
                <span className="flex-1 truncate text-muted-foreground">{u}</span>
                <button onClick={() => setUpdateForm({ ...updateForm, media_urls: updateForm.media_urls.filter((_, j) => j !== i) })} className="text-red-400 hover:text-red-300">X</button>
              </div>
              )}
            </div>
            <div className="flex gap-3">
              <Button variant="outline" className="flex-1" onClick={() => setUpdateDialogOpen(false)}>Cancel</Button>
              <Button className="flex-1" onClick={submitUpdate} disabled={saving || !updateForm.title}>
                {saving ? "Posting..." : "Post Update"}
              </Button>
            </div>
          </div>
        </DialogContent>
      </Dialog>

      {selectedMedia &&
      <div className="fixed inset-0 z-50 bg-black/90 flex items-center justify-center p-4" onClick={() => setSelectedMedia(null)}>
        <img src={selectedMedia} alt="" className="max-w-full max-h-full rounded-xl object-contain" />
      </div>
      }
    </div>
  );
}
