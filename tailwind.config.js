/** @type {import('tailwindcss').Config} */
export default {
    content: [
        "./index.html",
        "./src/**/*.{js,ts,jsx,tsx}",
    ],
    theme: {
        extend: {
            colors: {
                bg: "#050508",
                surface: "#0D0D14",
                surface2: "#13131E",
                purple: {
                    DEFAULT: "#8B5CF6",
                    light: "#A78BFA",
                },
                critical: "#FF3B30",
                important: "#FF9F0A",
                green: "#34D399",
                text: {
                    DEFAULT: "#F0F0FF",
                    muted: "#6B7280",
                },
                border: "rgba(255,255,255,0.06)",
            },
            fontFamily: {
                heading: ["'Space Grotesk'", "sans-serif"],
                body: ["Inter", "sans-serif"],
            },
            animation: {
                'blink': 'blink 1s cubic-bezier(0.4, 0, 0.6, 1) infinite',
                'float': 'float 6s ease-in-out infinite',
                'marquee': 'marquee 25s linear infinite',
                'glow': 'glow 10s ease-in-out infinite',
            },
            keyframes: {
                blink: {
                    '0%, 100%': { opacity: 1 },
                    '50%': { opacity: 0.3 },
                },
                float: {
                    '0%, 100%': { transform: 'translateY(0)' },
                    '50%': { transform: 'translateY(-20px)' },
                },
                marquee: {
                    '0%': { transform: 'translateX(0)' },
                    '100%': { transform: 'translateX(-50%)' },
                },
                glow: {
                    '0%, 100%': { transform: 'translate(0, 0)', opacity: 0.3 },
                    '33%': { transform: 'translate(30px, -50px)', opacity: 0.5 },
                    '66%': { transform: 'translate(-20px, 40px)', opacity: 0.4 },
                }
            }
        },
    },
    plugins: [],
}
