import React, { useEffect, useRef, useState } from 'react';
import { motion, useSpring, useMotionValue } from 'framer-motion';

export const GlobalEffects = () => {
    const canvasRef = useRef(null);
    const [cursorVariant, setCursorVariant] = useState('default');

    // Custom Cursor
    const mouseX = useMotionValue(-100);
    const mouseY = useMotionValue(-100);
    const ringX = useSpring(mouseX, { damping: 25, stiffness: 250 });
    const ringY = useSpring(mouseY, { damping: 25, stiffness: 250 });

    useEffect(() => {
        const handleMouseMove = (e) => {
            mouseX.set(e.clientX);
            mouseY.set(e.clientY);

            const target = e.target;
            if (target.closest('button, a, .interactive')) {
                setCursorVariant('hover');
            } else if (target.closest('.critical-zone')) {
                setCursorVariant('critical');
            } else {
                setCursorVariant('default');
            }
        };

        window.addEventListener('mousemove', handleMouseMove);
        return () => window.removeEventListener('mousemove', handleMouseMove);
    }, []);

    // Particle Canvas
    useEffect(() => {
        const canvas = canvasRef.current;
        if (!canvas) return;
        const ctx = canvas.getContext('2d');
        let animationFrameId;

        const particles = [];
        const particleCount = 80;

        const resize = () => {
            canvas.width = window.innerWidth;
            canvas.height = window.innerHeight;
        };

        class Particle {
            constructor() {
                this.reset();
            }
            reset() {
                this.x = Math.random() * canvas.width;
                this.y = Math.random() * canvas.height;
                this.vx = (Math.random() - 0.5) * 0.5;
                this.vy = (Math.random() - 0.5) * 0.5;
                this.size = Math.random() * 2;
            }
            update() {
                this.x += this.vx;
                this.y += this.vy;
                if (this.x < 0 || this.x > canvas.width) this.vx *= -1;
                if (this.y < 0 || this.y > canvas.height) this.vy *= -1;
            }
            draw() {
                ctx.beginPath();
                ctx.arc(this.x, this.y, this.size, 0, Math.PI * 2);
                ctx.fillStyle = 'rgba(139, 92, 246, 0.4)';
                ctx.fill();
            }
        }

        for (let i = 0; i < particleCount; i++) particles.push(new Particle());

        const animate = () => {
            ctx.clearRect(0, 0, canvas.width, canvas.height);

            particles.forEach((p, i) => {
                p.update();
                p.draw();

                for (let j = i + 1; j < particles.length; j++) {
                    const p2 = particles[j];
                    const dx = p.x - p2.x;
                    const dy = p.y - p2.y;
                    const dist = Math.sqrt(dx * dx + dy * dy);

                    if (dist < 120) {
                        ctx.beginPath();
                        ctx.strokeStyle = `rgba(139, 92, 246, ${0.1 * (1 - dist / 120)})`;
                        ctx.lineWidth = 0.5;
                        ctx.moveTo(p.x, p.y);
                        ctx.lineTo(p2.x, p2.y);
                        ctx.stroke();
                    }
                }
            });

            animationFrameId = requestAnimationFrame(animate);
        };

        window.addEventListener('resize', resize);
        resize();
        animate();

        return () => {
            window.removeEventListener('resize', resize);
            cancelAnimationFrame(animationFrameId);
        };
    }, []);

    return (
        <>
            <canvas ref={canvasRef} className="fixed inset-0 pointer-events-none z-0" />
            <div className="grid-bg" />
            <div className="noise-overlay" />

            {/* Moving Glow Orbs */}
            <div className="fixed inset-0 overflow-hidden pointer-events-none z-0">
                <motion.div
                    animate={{ x: [0, 100, 0], y: [0, -50, 0] }}
                    transition={{ duration: 20, repeat: Infinity, ease: "easeInOut" }}
                    className="absolute -top-[20%] -right-[10%] w-[700px] h-[700px] bg-purple/10 rounded-full blur-[120px]"
                />
                <motion.div
                    animate={{ x: [0, -80, 0], y: [0, 60, 0] }}
                    transition={{ duration: 25, repeat: Infinity, ease: "easeInOut" }}
                    className="absolute -bottom-[10%] -left-[10%] w-[500px] h-[500px] bg-critical/5 rounded-full blur-[120px]"
                />
                <motion.div
                    animate={{ x: [0, 40, 0], y: [0, 80, 0] }}
                    transition={{ duration: 18, repeat: Infinity, ease: "easeInOut" }}
                    className="absolute bottom-[10%] left-[40%] w-[400px] h-[400px] bg-purple/5 rounded-full blur-[120px]"
                />
            </div>

            {/* Custom Cursor */}
            <motion.div
                className="fixed top-0 left-0 w-3 h-3 bg-purple rounded-full z-[10000] pointer-events-none"
                style={{ x: mouseX, y: mouseY, translateX: -6, translateY: -6 }}
            />
            <motion.div
                className={`fixed top-0 left-0 w-10 h-10 border border-purple rounded-full z-[10000] pointer-events-none transition-colors duration-300 ${cursorVariant === 'critical' ? 'border-critical' : 'border-purple'
                    }`}
                style={{ x: ringX, y: ringY, translateX: -20, translateY: -20 }}
                animate={{ scale: cursorVariant === 'default' ? 1 : 1.5 }}
            />
        </>
    );
};
