/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        industrial: {
          bg: "#090d16",
          card: "#0f172a",
          border: "#1e293b",
          accent: "#f59e0b",
          flame: "#ea580c",
          cyan: "#0ea5e9",
          emerald: "#10b981",
        }
      }
    },
  },
  plugins: [],
}
