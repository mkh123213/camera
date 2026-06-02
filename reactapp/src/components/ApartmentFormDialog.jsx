import { useState } from "react";
import { base44 } from "@/api/base44Client";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Dialog, DialogContent, DialogHeader, DialogTitle } from "@/components/ui/dialog";

const empty = {
  unit_number: "",
  floor: "",
  project_id: "",
  apartment_type: "1br",
  total_area: "",
  owner_name: "",
  owner_email: "",
  owner_phone: "",
  status: "not_started",
  progress: 0,
  estimated_completion_date: ""
};

export default function ApartmentFormDialog({ open, onClose, onSaved, projects, editing }) {
  const [form, setForm] = useState(editing ? { ...empty, ...editing } : empty);
  const [saving, setSaving] = useState(false);

  const save = async () => {
    setSaving(true);
    const data = {
      ...form,
      floor: form.floor ? Number(form.floor) : undefined,
      total_area: form.total_area ? Number(form.total_area) : undefined,
      progress: form.progress ? Number(form.progress) : 0
    };
    if (editing) {
      await base44.entities.Apartment.update(editing.id, data);
    } else {
      await base44.entities.Apartment.create(data);
    }
    setSaving(false);
    onSaved?.();
    onClose();
  };

  return (
    <Dialog open={open} onOpenChange={onClose}>
      <DialogContent className="max-w-lg max-h-[90vh] overflow-y-auto">
        <DialogHeader>
          <DialogTitle>{editing ? "Edit Unit" : "Add Apartment Unit"}</DialogTitle>
        </DialogHeader>
        <div className="space-y-4">
          <div className="grid grid-cols-2 gap-3">
            <div className="space-y-2">
              <Label>Unit Number *</Label>
              <Input value={form.unit_number} onChange={(e) => setForm({ ...form, unit_number: e.target.value })} placeholder="e.g. 301" />
            </div>
            <div className="space-y-2">
              <Label>Floor</Label>
              <Input type="number" value={form.floor} onChange={(e) => setForm({ ...form, floor: e.target.value })} placeholder="3" />
            </div>
          </div>
          <div className="space-y-2">
            <Label>Project *</Label>
            <Select value={form.project_id} onValueChange={(v) => setForm({ ...form, project_id: v })}>
              <SelectTrigger><SelectValue placeholder="Select project" /></SelectTrigger>
              <SelectContent>
                {projects.map((p) => (
                  <SelectItem key={p.id} value={p.id}>{p.name}</SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div className="space-y-2">
              <Label>Type</Label>
              <Select value={form.apartment_type} onValueChange={(v) => setForm({ ...form, apartment_type: v })}>
                <SelectTrigger><SelectValue /></SelectTrigger>
                <SelectContent>
                  {["studio", "1br", "2br", "3br", "4br", "penthouse"].map((t) => (
                    <SelectItem key={t} value={t} className="uppercase">{t}</SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </div>
            <div className="space-y-2">
              <Label>Area (m²)</Label>
              <Input type="number" value={form.total_area} onChange={(e) => setForm({ ...form, total_area: e.target.value })} placeholder="120" />
            </div>
          </div>
          <div className="space-y-2">
            <Label>Stage</Label>
            <Select value={form.status} onValueChange={(v) => setForm({ ...form, status: v })}>
              <SelectTrigger><SelectValue /></SelectTrigger>
              <SelectContent>
                {["not_started", "foundation", "structural", "mep", "finishing", "quality_assurance", "completed"].map((s) => (
                  <SelectItem key={s} value={s} className="capitalize">{s.replace("_", " ")}</SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>
          <div className="space-y-2">
            <Label>Progress (%)</Label>
            <Input type="number" min="0" max="100" value={form.progress} onChange={(e) => setForm({ ...form, progress: e.target.value })} placeholder="0" />
          </div>
          <div className="border-t border-border pt-4">
            <p className="text-xs font-semibold text-muted-foreground uppercase tracking-wider mb-3">Owner Info</p>
            <div className="space-y-3">
              <div className="space-y-2">
                <Label>Owner Name</Label>
                <Input value={form.owner_name} onChange={(e) => setForm({ ...form, owner_name: e.target.value })} placeholder="Full name" />
              </div>
              <div className="grid grid-cols-2 gap-3">
                <div className="space-y-2">
                  <Label>Owner Email</Label>
                  <Input type="email" value={form.owner_email} onChange={(e) => setForm({ ...form, owner_email: e.target.value })} placeholder="owner@email.com" />
                </div>
                <div className="space-y-2">
                  <Label>Phone</Label>
                  <Input value={form.owner_phone} onChange={(e) => setForm({ ...form, owner_phone: e.target.value })} placeholder="+966..." />
                </div>
              </div>
            </div>
          </div>
          <div className="space-y-2">
            <Label>Est. Completion</Label>
            <Input type="date" value={form.estimated_completion_date} onChange={(e) => setForm({ ...form, estimated_completion_date: e.target.value })} />
          </div>
          <div className="flex gap-3 pt-2">
            <Button variant="outline" className="flex-1" onClick={onClose}>Cancel</Button>
            <Button className="flex-1" onClick={save} disabled={saving || !form.unit_number || !form.project_id}>
              {saving ? "Saving..." : "Save Unit"}
            </Button>
          </div>
        </div>
      </DialogContent>
    </Dialog>
  );
}
