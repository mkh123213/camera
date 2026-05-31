import { useState, useEffect } from "react";
import { base44 } from "@/api/base44Client";
import { Plus, Camera, Power, Pencil, Trash2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Dialog, DialogContent, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Switch } from "@/components/ui/switch";
import { cn } from "@/lib/utils";

const empty = { name: "", project_id: "", location: "", embed_url: "", camera_type: "embed", is_active: true };

export default function Cameras() {
  const [cameras, setCameras] = useState([]);
  const [projects, setProjects] = useState([]);
  const [loading, setLoading] = useState(true);
  const [dialogOpen, setDialogOpen] = useState(false);
  const [editing, setEditing] = useState(null);
  const [form, setForm] = useState(empty);
  const [saving, setSaving] = useState(false);
  const [user, setUser] = useState(null);

  useEffect(() => {
    base44.auth.me().then(setUser).catch(() => {});
    loadData();
  }, []);

  const loadData = async () => {
    setLoading(true);
    const [c, p] = await Promise.all([
      base44.entities.Camera.list("-created_date"),
      base44.entities.Project.list("-created_date")
    ]);
    setCameras(c);
    setProjects(p);
    setLoading(false);
  };

  const openNew = () => {
    setEditing(null);
    setForm(empty);
    setDialogOpen(true);
  };

  const openEdit = (c) => {
    setEditing(c);
    setForm({ ...empty, ...c });
    setDialogOpen(true);
  };

  const save = async () => {
    setSaving(true);
    if (editing) {
      await base44.entities.Camera.update(editing.id, form);
    } else {
      await base44.entities.Camera.create(form);
      await base44.entities.AuditLog.create({
        action_type: "camera_added",
        user_email: user?.email || "",
        user_name: user?.full_name || "",
        entity_type: "Camera",
        entity_name: form.name,
        details: `Camera "${form.name}" added`
      });
    }
    setSaving(false);
    setDialogOpen(false);
    loadData();
  };

  const toggleCamera = async (cam) => {
    await base44.entities.Camera.update(cam.id, { is_active: !cam.is_active });
    loadData();
  };

  const deleteCamera = async (cam) => {
    if (!confirm(`Delete camera "${cam.name}"?`)) return;
    await base44.entities.Camera.delete(cam.id);
    loadData();
  };

  const getProjectName = (id) => projects.find((p) => p.id === id)?.name || "Unknown";

  return (
    <div className="p-4 lg:p-6 space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-foreground">Live Cameras</h1>
          <p className="text-muted-foreground text-sm mt-1">
            {cameras.filter((c) => c.is_active).length} active feeds
          </p>
        </div>
        <Button onClick={openNew} className="gap-2">
          <Plus className="w-4 h-4" /> Add Camera
        </Button>
      </div>

      {loading ? (
        <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">
          {[...Array(3)].map((_, i) => (
            <div key={i} className="glass-card rounded-xl h-64 animate-pulse" />
          ))}
        </div>
      ) : cameras.length === 0 ? (
        <div className="glass-card rounded-xl p-12 text-center">
          <Camera className="w-12 h-12 text-muted-foreground mx-auto mb-4" />
          <p className="text-foreground font-medium">No cameras configured</p>
          <p className="text-muted-foreground text-sm mt-1">Add your first camera feed</p>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-4">
          {cameras.map((cam) => (
            <div key={cam.id} className={cn("glass-card rounded-xl overflow-hidden", !cam.is_active && "opacity-60")}>
              <div className="relative h-52 bg-surface-2">
                {cam.is_active && cam.embed_url ? (
                  <iframe
                    src={cam.embed_url}
                    className="w-full h-full"
                    frameBorder="0"
                    allowFullScreen
                    title={cam.name}
                  />
                ) : (
                  <div className="w-full h-full flex flex-col items-center justify-center gap-2">
                    <Camera className="w-10 h-10 text-muted-foreground/30" />
                    <p className="text-xs text-muted-foreground">
                      {cam.is_active ? "No feed URL" : "Camera offline"}
                    </p>
                  </div>
                )}
                {cam.is_active && (
                  <div className="absolute top-3 left-3 flex items-center gap-1.5 bg-red-500/90 backdrop-blur-sm text-white text-xs px-2 py-1 rounded-full">
                    <div className="w-1.5 h-1.5 rounded-full bg-white animate-pulse" />
                    LIVE
                  </div>
                )}
              </div>
              <div className="p-4 flex items-center gap-3">
                <div className="flex-1 min-w-0">
                  <p className="font-medium text-foreground truncate">{cam.name}</p>
                  <p className="text-xs text-muted-foreground truncate">
                    {cam.location || getProjectName(cam.project_id)}
                  </p>
                </div>
                <div className="flex items-center gap-2">
                  <Switch checked={cam.is_active} onCheckedChange={() => toggleCamera(cam)} />
                  <button
                    onClick={() => openEdit(cam)}
                    className="p-1.5 rounded-md hover:bg-secondary text-muted-foreground hover:text-foreground transition-colors"
                  >
                    <Pencil className="w-3.5 h-3.5" />
                  </button>
                  <button
                    onClick={() => deleteCamera(cam)}
                    className="p-1.5 rounded-md hover:bg-red-500/10 text-muted-foreground hover:text-red-400 transition-colors"
                  >
                    <Trash2 className="w-3.5 h-3.5" />
                  </button>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}

      <Dialog open={dialogOpen} onOpenChange={setDialogOpen}>
        <DialogContent className="max-w-md">
          <DialogHeader>
            <DialogTitle>{editing ? "Edit Camera" : "Add Camera"}</DialogTitle>
          </DialogHeader>
          <div className="space-y-4">
            <div className="space-y-2">
              <Label>Camera Name *</Label>
              <Input
                value={form.name}
                onChange={(e) => setForm({ ...form, name: e.target.value })}
                placeholder="e.g. Tower A - Entrance"
              />
            </div>
            <div className="space-y-2">
              <Label>Project</Label>
              <Select value={form.project_id} onValueChange={(v) => setForm({ ...form, project_id: v })}>
                <SelectTrigger>
                  <SelectValue placeholder="Select project" />
                </SelectTrigger>
                <SelectContent>
                  {projects.map((p) => (
                    <SelectItem key={p.id} value={p.id}>
                      {p.name}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
            <div className="space-y-2">
              <Label>Location / Description</Label>
              <Input
                value={form.location}
                onChange={(e) => setForm({ ...form, location: e.target.value })}
                placeholder="e.g. Floor 3, East Wing"
              />
            </div>
            <div className="space-y-2">
              <Label>Feed URL *</Label>
              <Input
                value={form.embed_url}
                onChange={(e) => setForm({ ...form, embed_url: e.target.value })}
                placeholder="https://..."
              />
              <p className="text-xs text-muted-foreground">Embed URL, HLS stream, or snapshot URL</p>
            </div>
            <div className="flex items-center gap-3">
              <Switch checked={form.is_active} onCheckedChange={(v) => setForm({ ...form, is_active: v })} />
              <Label>Active</Label>
            </div>
            <div className="flex gap-3 pt-2">
              <Button variant="outline" className="flex-1" onClick={() => setDialogOpen(false)}>
                Cancel
              </Button>
              <Button
                className="flex-1"
                onClick={save}
                disabled={saving || !form.name || !form.embed_url}
              >
                {saving ? "Saving..." : "Save Camera"}
              </Button>
            </div>
          </div>
        </DialogContent>
      </Dialog>
    </div>
  );
}
