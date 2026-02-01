import { cn } from "@/lib/utils";

type Tone = "gray" | "blue" | "green" | "yellow" | "red" | "purple";

const toneClasses: Record<Tone, string> = {
  gray: "bg-gray-100 text-gray-800 border-gray-200",
  blue: "bg-blue-100 text-blue-800 border-blue-200",
  green: "bg-green-100 text-green-800 border-green-200",
  yellow: "bg-yellow-100 text-yellow-800 border-yellow-200",
  red: "bg-red-100 text-red-800 border-red-200",
  purple: "bg-purple-100 text-purple-800 border-purple-200",
};

function normalize(value: string) {
  return value.toLowerCase().trim().replace(/\s+/g, "_");
}

export function StatusBadge({
  value,
  className,
  map,
}: {
  value?: string | null;
  className?: string;
  map?: Record<string, Tone>;
}) {
  const raw = value ?? "unknown";
  const key = normalize(String(raw));

  const tone: Tone =
    (map && map[key]) ||
    (key.includes("success") || key === "completed" || key === "confirmed" || key === "approved" ? "green" : undefined) ||
    (key.includes("warn") || key === "scheduled" || key === "pending" || key === "followup" || key === "follow_up" ? "yellow" : undefined) ||
    (key.includes("reject") || key.includes("cancel") || key.includes("missed") || key === "error" ? "red" : undefined) ||
    (key.includes("new") ? "blue" : undefined) ||
    "gray";

  return (
    <span
      className={cn(
        "inline-flex px-3 py-1.5 rounded-xl text-xs font-bold border-2 capitalize",
        toneClasses[tone],
        className
      )}
      title={String(raw)}
    >
      {String(raw).replaceAll("_", " ")}
    </span>
  );
}

