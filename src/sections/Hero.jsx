import React, { useState, useEffect } from 'react';
import { motion, useMotionValue, useSpring, useTransform } from 'framer-motion';
import { Badge } from '../components/ui/Badge';
import { Button } from '../components/ui/Button';
import { PhoneMockup } from '../components/ui/PhoneMockup';
import { NotificationCard } from '../components/ui/NotificationCard';
import { AlertCircle, Calendar, Layers } from 'lucide-react';

const Hero = () => {
    const mouseX = useMotionValue(0);
    const mouseY = useMotionValue(0);

    const springX = useSpring(mouseX, { stiffness: 100, damping: 30 });
    const springY = useSpring(mouseY, { stiffness: 100, damping: 30 });

    const rotateX = useTransform(springY, [-500, 500], [10, -10]);
    const rotateY = useTransform(springX, [-500, 500], [-10, 10]);

    const handleMouseMove = (e) => {
        const rect = e.currentTarget.getBoundingClientRect();
        const x = e.clientX - (rect.left + rect.width / 2);
        const y = e.clientY - (rect.top + rect.height / 2);
        mouseX.set(x);
        mouseY.set(y);
    };

    const handleMouseLeave = () => {
        mouseX.set(0);
        mouseY.set(0);
    };

    return (
        <section
            onMouseMove={handleMouseMove}
            onMouseLeave={handleMouseLeave}
            className="relative pt-44 pb-32 overflow-hidden flex flex-col items-center text-center"
        >
            <motion.div
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ duration: 0.8 }}
                className="max-w-4xl px-6 relative z-10"
            >
                <div className="flex items-center justify-center gap-3 mb-8">
                    <Badge variant="purple" pulsing className="px-4 py-1.5 border-purple/30 bg-purple/10">
                        Smart Notification Management
                    </Badge>
                </div>

                <h1 className="text-6xl md:text-8xl font-black mb-8 leading-[0.9] tracking-[-0.04em]">
                    Stop the noise.<br />
                    <span className="text-gradient">Keep what matters.</span>
                </h1>

                <p className="text-lg md:text-xl text-muted mb-12 max-w-2xl mx-auto leading-relaxed font-medium">
                    PINGWISE replaces digital overwhelm with clarity — surfacing only what truly needs your attention, right when it matters.
                </p>

                <div className="flex flex-wrap items-center justify-center gap-6 mb-24">
                    <Button className="px-10 py-4 text-base bg-gradient-to-br from-purple to-purple-light shadow-[0_20px_40px_rgba(139,92,246,0.3)] hover:shadow-[0_20px_60px_rgba(139,92,246,0.4)]">
                        Explore Screens ↓
                    </Button>
                    <Button variant="ghost" className="px-10 py-4 text-base border-white/10 hover:border-purple/30 hover:bg-white/5">
                        Read the Abstract
                    </Button>
                </div>
            </motion.div>

            {/* Hero Phone Cluster */}
            <div className="relative w-full max-w-6xl h-[600px] mt-10 perspective-[2000px]">
                {/* Glow Ring Behind Center Phone */}
                <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 w-[500px] h-[500px] bg-purple/20 rounded-full blur-[100px] z-0 animate-pulse" />

                <div className="flex items-center justify-center gap-[-40px] md:gap-[-100px]">
                    {/* Left Phone */}
                    <motion.div
                        initial={{ opacity: 0, x: -50, rotate: -15 }}
                        animate={{ opacity: 0.4, x: 0, rotate: -6 }}
                        style={{ translateY: useTransform(springY, [-500, 500], [20, -20]) }}
                        transition={{ duration: 1, delay: 0.2 }}
                        className="hidden md:block scale-75 mt-20"
                    >
                        <PhoneMockup floating={true} className="border-white/5 bg-surface/40">
                            <div className="p-4 space-y-4 opacity-50 grayscale">
                                <div className="h-6 w-2/3 bg-white/10 rounded-full" />
                                <div className="h-32 w-full bg-critical/20 rounded-2xl border border-critical/30" />
                                <div className="h-24 w-full bg-white/5 rounded-2xl" />
                            </div>
                        </PhoneMockup>
                    </motion.div>

                    {/* Center Phone (The Main Interactive Unit) */}
                    <motion.div
                        style={{ rotateX, rotateY }}
                        initial={{ opacity: 0, scale: 0.9, y: 50 }}
                        animate={{ opacity: 1, scale: 1, y: 0 }}
                        transition={{ duration: 1 }}
                        className="z-20 scale-90 md:scale-100"
                    >
                        <PhoneMockup floating={true} className="border-purple/20 shadow-[0_40px_100px_rgba(0,0,0,0.8)] bg-surface/80">
                            <div className="flex flex-col gap-4">
                                <div className="flex items-center justify-between mb-2">
                                    <h3 className="font-heading font-black text-lg tracking-tight uppercase text-purple-light">Priorities</h3>
                                    <span className="text-[10px] text-muted font-bold tracking-widest">FEB 21</span>
                                </div>
                                <NotificationCard
                                    priority="critical"
                                    title="Fee Payment Due Today"
                                    subtitle="5h 48m remaining"
                                    icon={AlertCircle}
                                />
                                <NotificationCard
                                    priority="important"
                                    title="Assignment Submission"
                                    subtitle="Due Tomorrow"
                                    icon={Calendar}
                                />
                                <NotificationCard
                                    priority="info"
                                    title="15 Batched Updates"
                                    subtitle="View when ready"
                                    icon={Layers}
                                />
                            </div>
                        </PhoneMockup>
                    </motion.div>

                    {/* Right Phone */}
                    <motion.div
                        initial={{ opacity: 0, x: 50, rotate: 15 }}
                        animate={{ opacity: 0.4, x: 0, rotate: 6 }}
                        style={{ translateY: useTransform(springY, [-500, 500], [-30, 30]) }}
                        transition={{ duration: 1, delay: 0.4 }}
                        className="hidden md:block scale-75 mt-20"
                    >
                        <PhoneMockup floating={true} className="border-white/5 bg-surface/40">
                            <div className="p-4 space-y-4 opacity-50 grayscale">
                                <div className="h-6 w-1/2 bg-white/10 rounded-full" />
                                <div className="h-4 w-full bg-white/5 rounded-full" />
                                <div className="h-4 w-5/6 bg-white/5 rounded-full" />
                                <div className="h-20 w-full bg-purple/10 rounded-2xl border border-purple/20" />
                            </div>
                        </PhoneMockup>
                    </motion.div>
                </div>
            </div>
        </section>
    );
};

export default Hero;
