import { Outlet, Link, useLocation, useNavigate } from "react-router-dom";
import { useState, useEffect } from "react";
import { base44 } from "@/api/base44Client";
import {
  LayoutDashboard,
  Building2,
  Home,
  Camera,
  FileText,
  LogOut,
  Menu,
  X,
  ChevronDown,
  Bell,
  HardHat
} from "lucide-react";
import { cn } from "@/lib/utils";

const adminNav = [
  { icon: LayoutDashboard, label: "Dashboard", path: "/" },
  { icon: Building2, label: "Projects", path: "/projects" },
  { icon: Home, label: "Apartments", path: "/apartments" },
  { icon: Camera, label: "Cameras", path: "/cameras" },
  { icon: FileText, label: "Audit Log", path: "/audit-log" }
];

const managerNav = [
  { icon: LayoutDashboard, label: "Dashboard", path: "/" },
  { icon: Building2, label: "Projects", path: "/projects" },
  { icon: Home, label: "Apartments", path: "/apartments" }
];

const ownerNav = [
  { icon: Home, label: "My Apartment", path: "/owner-portal" }
];

export default function Layout() {
  const [user, setUser] = useState(null);
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const location = useLocation();
  const navigate = useNavigate();

  useEffect(() => {
    base44.auth.me().then(setUser).catch(() => {});
  }, []);

  const getNav = () => {
    if (!user) return [];
    if (user.role === "admin") return adminNav;
    if (user.role === "manager") return managerNav;
    if (user.role === "owner") return ownerNav;
    return adminNav;
  };

  const navItems = getNav();

  const handleLogout = () => {
    base44.auth.logout("/login");
  };

  return (
    <div className="flex h-screen bg-background overflow-hidden">
      {sidebarOpen && (
        <div
          className="fixed inset-0 bg-black/60 z-20 lg:hidden"
          onClick={() => setSidebarOpen(false)}
        />
      )}

      <aside
        className={cn(
          "fixed lg:static inset-y-0 left-0 z-30 w-64 flex flex-col transition-transform duration-300",
          "bg-[#080e1a] border-r border-border",
          sidebarOpen ? "translate-x-0" : "-translate-x-full lg:translate-x-0"
        )}
      >
        <div className="flex items-center gap-3 px-6 py-5 border-b border-border">
          <div className="w-9 h-9 rounded-lg gradient-blue flex items-center justify-center glow-blue">
            <HardHat className="w-5 h-5 text-white" />
          </div>
          <div>
            <p className="font-bold text-foreground text-sm tracking-wide">BuildTrack</p>
            <p className="text-xs text-muted-foreground">Construction Portal</p>
          </div>
          <button
            className="ml-auto lg:hidden"
            onClick={() => setSidebarOpen(false)}
          >
            <X className="w-4 h-4 text-muted-foreground" />
          </button>
        </div>

        <nav className="flex-1 py-4 px-3 space-y-1 overflow-y-auto">
          {navItems.map((item) => {
            const active = location.pathname === item.path ||
              (item.path !== "/" && location.pathname.startsWith(item.path));
            return (
              <Link
                key={item.path}
                to={item.path}
                onClick={() => setSidebarOpen(false)}
                className={cn(
                  "flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-medium transition-all duration-200",
                  active ? "nav-active text-primary" : "text-muted-foreground hover:text-foreground hover:bg-secondary"
                )}
              >
                <item.icon className={cn("w-4 h-4", active ? "text-primary" : "")} />
                {item.label}
              </Link>
            );
          })}
        </nav>

        <div className="p-4 border-t border-border">
          {user && (
            <div className="flex items-center gap-3">
              <div className="w-8 h-8 rounded-full gradient-blue flex items-center justify-center text-xs font-bold text-white">
                {user.full_name?.[0] || user.email?.[0] || "U"}
              </div>
              <div className="flex-1 min-w-0">
                <p className="text-xs font-medium text-foreground truncate">{user.full_name || "User"}</p>
                <p className="text-xs text-muted-foreground truncate capitalize">{user.role || "admin"}</p>
              </div>
              <button
                onClick={handleLogout}
                className="p-1.5 rounded-md hover:bg-secondary text-muted-foreground hover:text-foreground transition-colors"
                title="Logout"
              >
                <LogOut className="w-3.5 h-3.5" />
              </button>
            </div>
          )}
        </div>
      </aside>

      <div className="flex-1 flex flex-col min-w-0 overflow-hidden">
        <header className="flex items-center gap-4 px-4 lg:px-6 h-14 border-b border-border bg-card/50 backdrop-blur-sm flex-shrink-0">
          <button
            className="lg:hidden p-1.5 rounded-md hover:bg-secondary text-muted-foreground"
            onClick={() => setSidebarOpen(true)}
          >
            <Menu className="w-5 h-5" />
          </button>
          <div className="flex-1" />
          <div className="flex items-center gap-2">
            <div className="w-2 h-2 rounded-full bg-bt-success animate-pulse-slow" />
            <span className="text-xs text-muted-foreground hidden sm:block">System Online</span>
          </div>
        </header>

        <main className="flex-1 overflow-y-auto">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
