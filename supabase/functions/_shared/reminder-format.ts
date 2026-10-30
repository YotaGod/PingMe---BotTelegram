const weekdayLabels: Record<string, string> = {
  sunday: "Minggu",
  monday: "Senin",
  tuesday: "Selasa",
  wednesday: "Rabu",
  thursday: "Kamis",
  friday: "Jumat",
  saturday: "Sabtu",
};

const monthLabels = [
  "Januari", "Februari", "Maret", "April", "Mei", "Juni",
  "Juli", "Agustus", "September", "Oktober", "November", "Desember",
];

export function formatRecurrenceLabel(reminder: {
  schedule_type: string;
  recurrence_rule?: Record<string, unknown> | null;
}) {
  if (reminder.schedule_type === "one_time") return "🔁 Sekali saja";
  const rule = reminder.recurrence_rule ?? {};
  const frequency = String(rule.frequency ?? reminder.schedule_type);
  if (frequency === "daily") return "🔁 Setiap hari";
  if (frequency === "weekly") {
    const days = Array.isArray(rule.days)
      ? rule.days.filter((day): day is string => typeof day === "string")
      : [];
    if (
      days.length === 5 &&
      ["monday", "tuesday", "wednesday", "thursday", "friday"].every((day) => days.includes(day))
    ) return "🔁 Senin–Jumat";
    const labels = days.map((day) => weekdayLabels[day.toLowerCase()] ?? day);
    return labels.length ? `🔁 Setiap minggu · ${labels.join(", ")}` : "🔁 Setiap minggu";
  }
  if (frequency === "monthly") {
    const day = Number(rule.day);
    return Number.isInteger(day) && day >= 1 && day <= 31
      ? `🔁 Setiap bulan · tanggal ${day}`
      : "🔁 Setiap bulan";
  }
  if (frequency === "yearly") {
    const month = Number(rule.month);
    const day = Number(rule.day);
    return Number.isInteger(month) && month >= 1 && month <= 12 && Number.isInteger(day) && day >= 1 && day <= 31
      ? `🔁 Setiap tahun · ${day} ${monthLabels[month - 1]}`
      : "🔁 Setiap tahun";
  }
  return "🔁 Berulang";
}
