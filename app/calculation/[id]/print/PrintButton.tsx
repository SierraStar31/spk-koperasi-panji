"use client";

export default function PrintButton() {
  return (
    <button
      onClick={() => window.print()}
      className="px-4 py-2 bg-[#1b4d3e] text-white text-sm font-medium rounded-md hover:bg-[#143a2e] shadow-sm transition-colors cursor-pointer print:hidden"
    >
      Cetak / Simpan PDF
    </button>
  );
}
