import React, { useState } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { Tabs } from '../components/ui/Tabs';
import { PhoneMockup } from '../components/ui/PhoneMockup';
import { Badge } from '../components/ui/Badge';
import { Button } from '../components/ui/Button';
import { NotificationCard } from '../components/ui/NotificationCard';
import { cn } from '../lib/utils';
import { AlertCircle, Calendar, Layers, CheckCircle2, BarChart3, BellRing, Smartphone, ToggleRight } from 'lucide-react';

const Countdown = () => {
    const [time, setTime] = useState('5h 48m 22s');
    React.useEffect(() => {
        const timer = setInterval(() => {
            const now = new Date();
            setTime(now.toLocaleTimeString());
        }, 1000);
        return () => clearInterval(timer);
    }, []);
    return time;
};

const Screens = () => {
    const [activeTab, setActiveTab] = useState('dashboard');

    const tabs = [
        { id: 'dashboard', label: 'Smart Dashboard' },
        { id: 'critical', label: 'Critical Alert' },
        { id: 'escalation', label: 'Escalation' },
        { id: 'digest', label: 'Smart Digest' },
        { id: 'tracking', label: 'Tracking' },
    ];

    const screenContent = {
        dashboard: {
            title: "Smart Dashboard",
            description: "Get a clear snapshot of your digital life, categorized by urgency rather than application.",
            features: ["Real-time priority scoring", "Urgency-based grouping", "Action-oriented summaries", "Visual pressure indicators"],
            mockup: (
                <div className="space-y-4">
                    <div className="flex items-center justify-between mb-4">
                        <h3 className="font-heading font-black text-lg text-purple-light uppercase">Priorities</h3>
                        <Badge variant="purple">2 New</Badge>
                    </div>
                    <div className="space-y-3">
                        <div className="p-4 glass-card bg-critical/5 border-critical/10 flex items-center justify-between">
                            <div className="flex items-center gap-3">
                                <div className="w-2 h-2 rounded-full bg-critical animate-blink" />
                                <span className="text-sm font-bold">Critical Actions</span>
                            </div>
                            <span className="text-critical font-black">2</span>
                        </div>
                        <div className="p-4 glass-card bg-important/5 border-important/10 flex items-center justify-between">
                            <div className="flex items-center gap-3">
                                <div className="w-2 h-2 rounded-full bg-important shadow-[0_0_8px_#FF9F0A]" />
                                <span className="text-sm font-bold">Important Tasks</span>
                            </div>
                            <span className="text-important font-black">4</span>
                        </div>
                        <div className="p-4 glass-card bg-purple/5 border-purple/10 flex items-center justify-between">
                            <div className="flex items-center gap-3">
                                <div className="w-2 h-2 rounded-full bg-purple" />
                                <span className="text-sm font-bold">Informational</span>
                            </div>
                            <span className="text-purple-light font-black">15</span>
                        </div>
                    </div>
                </div>
            )
        },
        critical: {
            title: "Critical Alert View",
            description: "High-stakes alerts get focused UI and persistent escalation to ensure action.",
            features: ["Live deadline countdown", "Full-screen focus mode", "Persistent escalation", "One-tap action buttons"],
            mockup: (
                <div className="h-full flex flex-col justify-center animate-pulse-slow">
                    <div className="p-6 glass-card border-critical/30 bg-critical/5 text-center relative overflow-hidden group">
                        <div className="absolute top-0 left-0 w-full h-[2px] bg-critical animate-shimmer" />
                        <Badge variant="critical" pulsing className="mb-6 mx-auto uppercase tracking-tighter">Critical Alert</Badge>
                        <h4 className="text-xl font-black mb-1">Fee Payment Due</h4>
                        <p className="text-muted text-xs mb-8">Deadline: 11:59 PM</p>

                        <div className="text-5xl font-heading font-black text-critical mb-2 tracking-tighter drop-shadow-[0_0_20px_rgba(255,59,48,0.3)]">
                            <Countdown />
                        </div>
                        <p className="text-[10px] text-muted uppercase tracking-[3px] mb-10 font-bold">Until Deadline</p>

                        <div className="space-y-3">
                            <Button className="w-full bg-critical hover:bg-critical-dark py-4 text-xs font-black uppercase tracking-widest border-none shadow-xl shadow-critical/20">Pay Now →</Button>
                            <Button variant="ghost" className="w-full border-white/5 text-xs">Snooze 30 Min</Button>
                        </div>
                    </div>
                    <p className="text-[9px] text-center text-muted mt-6 uppercase tracking-widest font-bold">Alert repeats every 30 mins</p>
                </div>
            )
        },
        escalation: {
            title: "Escalation State",
            description: "When ignored, the system intensifies alerts gracefully without inducing panic.",
            features: ["Context-aware urgency", "Emergency contact sync", "Visual pressure cues", "Smart escalation logic"],
            mockup: (
                <div className="space-y-6 py-4">
                    <div className="p-6 glass-card border-critical/40 bg-critical/10 flex items-center justify-between animate-pulse">
                        <div>
                            <p className="text-critical text-[10px] font-black uppercase tracking-widest mb-1">Action Pending</p>
                            <p className="text-2xl font-black">3 hrs left</p>
                        </div>
                        <div className="w-4 h-4 rounded-full bg-critical shadow-[0_0_15px_#FF3B30] animate-blink" />
                    </div>

                    <div className="p-6 glass-card space-y-6">
                        <p className="text-sm font-medium text-text leading-relaxed">System is intelligently escalating to contacts based on your safety preferences.</p>
                        <div className="flex items-center justify-between pt-4 border-t border-white/5">
                            <span className="text-xs font-bold uppercase tracking-wider">Notify emergency contact</span>
                            <div className="w-10 h-5 bg-purple rounded-full relative shadow-inner">
                                <div className="absolute right-1 top-1 w-3 h-3 bg-white rounded-full" />
                            </div>
                        </div>
                    </div>
                </div>
            )
        },
        digest: {
            title: "Smart Digest View",
            description: "Low-priority updates are bundled into a calm summary to minimize interruptions.",
            features: ["Noise compression", "Topic bundling", "Serene grey design", "Scheduled summaries"],
            mockup: (
                <div className="space-y-6 text-center">
                    <div className="mb-8">
                        <h4 className="font-heading font-black text-2xl tracking-tight mb-2 uppercase">Quiet Bundle</h4>
                        <p className="text-xs text-muted font-medium uppercase tracking-[2px]">Daily Informational Summary</p>
                    </div>
                    <div className="space-y-3 text-left">
                        {[
                            { label: "Promotional", count: 3, icon: Smartphone },
                            { label: "Social Updates", count: 2, icon: BellRing },
                            { label: "App Updates", count: 1, icon: Layers }
                        ].map((item, i) => (
                            <div key={i} className="flex items-center justify-between p-4 glass-card bg-surface2/50 hover:bg-surface2 transition-colors">
                                <div className="flex items-center gap-4">
                                    <item.icon size={18} className="text-muted" />
                                    <span className="text-sm font-bold">{item.label}</span>
                                </div>
                                <span className="text-xs font-black text-muted">{item.count}</span>
                            </div>
                        ))}
                    </div>
                    <Button variant="ghost" className="w-full mt-6 border-purple/10 text-purple-light uppercase text-[10px] font-black tracking-widest">Open Full Digest</Button>
                </div>
            )
        },
        tracking: {
            title: "Action Tracking",
            description: "Visualize your attention management and build better digital habits.",
            features: ["Focus efficiency metrics", "Historical action rates", "Attention heatmaps", "Habit formation insights"],
            mockup: (
                <div className="space-y-8">
                    <div className="grid grid-cols-2 gap-4">
                        <div className="p-4 glass-card bg-green/5 border-green/10 text-center">
                            <CheckCircle2 size={20} className="mx-auto mb-2 text-green" />
                            <div className="text-2xl font-black text-green">3</div>
                            <div className="text-[9px] font-bold uppercase tracking-widest text-muted">Done</div>
                        </div>
                        <div className="p-4 glass-card bg-critical/5 border-critical/10 text-center">
                            <AlertCircle size={20} className="mx-auto mb-2 text-critical" />
                            <div className="text-2xl font-black text-critical">1</div>
                            <div className="text-[9px] font-bold uppercase tracking-widest text-muted">Pending</div>
                        </div>
                    </div>

                    <div className="p-6 glass-card relative overflow-hidden">
                        <div className="flex items-center justify-between mb-8">
                            <div className="flex items-center gap-3">
                                <BarChart3 className="text-purple" size={20} />
                                <span className="text-sm font-bold uppercase tracking-wider">Weekly Action</span>
                            </div>
                            <span className="text-xl font-black text-purple-light">82%</span>
                        </div>
                        <div className="flex items-end justify-between h-24 gap-1.5">
                            {[40, 60, 45, 90, 75, 82, 30].map((h, i) => (
                                <motion.div
                                    key={i}
                                    initial={{ height: 0 }}
                                    animate={{ height: `${h}%` }}
                                    transition={{ duration: 1, delay: i * 0.1 }}
                                    className={`w-full rounded-t-lg transition-all ${i === 5 ? 'bg-purple shadow-[0_0_15px_rgba(139,92,246,0.5)]' : 'bg-surface2'}`}
                                />
                            ))}
                        </div>
                        <div className="flex justify-between mt-4 text-[9px] font-bold text-muted uppercase tracking-tighter">
                            <span>M</span><span>T</span><span>W</span><span>T</span><span>F</span><span>S</span><span>S</span>
                        </div>
                    </div>
                </div>
            )
        }
    };

    return (
        <section id="screens" className="section-container relative">
            <div className="absolute top-0 left-1/2 -translate-x-1/2 w-[800px] h-[800px] bg-purple/10 rounded-full blur-[150px] -z-10 pointer-events-none" />

            <div className="flex flex-col items-center mb-16">
                <span className="text-purple font-bold tracking-[0.2em] uppercase text-xs mb-6 px-4 py-2 border border-purple/20 rounded-full bg-purple/5">Interactive Showcase</span>
                <h2 className="text-5xl md:text-6xl font-black text-center">Core Screens</h2>
            </div>

            <div className="grid lg:grid-cols-2 gap-20 items-center">
                <div className="order-2 lg:order-1 flex justify-center perspective-[2000px]">
                    <AnimatePresence mode="wait">
                        <motion.div
                            key={activeTab}
                            initial={{ opacity: 0, scale: 0.9, rotateY: -10 }}
                            animate={{ opacity: 1, scale: 1, rotateY: 0 }}
                            exit={{ opacity: 0, scale: 0.9, rotateY: 10 }}
                            transition={{ duration: 0.5 }}
                            className="relative z-10 w-full max-w-[340px]"
                        >
                            <PhoneMockup floating={true} className="border-white/10 bg-surface2/40 shadow-3xl shadow-black/80">
                                {screenContent[activeTab].mockup}
                            </PhoneMockup>
                            <div className="absolute -top-10 -right-10 z-20">
                                <motion.div
                                    animate={{ y: [0, -10, 0] }}
                                    transition={{ duration: 4, repeat: Infinity }}
                                    className="p-4 rounded-2xl glass-card border-purple/30 text-xs font-black uppercase tracking-widest text-purple shadow-2xl"
                                >
                                    Screen {Object.keys(screenContent).indexOf(activeTab) + 1}
                                </motion.div>
                            </div>
                        </motion.div>
                    </AnimatePresence>
                </div>

                <div className="order-1 lg:order-2 space-y-12">
                    <div className="p-2 bg-surface2 rounded-2xl inline-flex shadow-xl border border-white/5">
                        <div className="flex flex-wrap gap-2">
                            {tabs.map((tab) => (
                                <button
                                    key={tab.id}
                                    onClick={() => setActiveTab(tab.id)}
                                    className={cn(
                                        "px-6 py-3 rounded-xl text-[10px] font-black uppercase tracking-[2px] transition-all duration-300",
                                        activeTab === tab.id
                                            ? "bg-purple text-text shadow-lg shadow-purple/20"
                                            : "text-muted hover:text-text hover:bg-white/5"
                                    )}
                                >
                                    {tab.label}
                                </button>
                            ))}
                        </div>
                    </div>

                    <div className="space-y-8">
                        <motion.div
                            key={`${activeTab}-header`}
                            initial={{ opacity: 0, y: 20 }}
                            animate={{ opacity: 1, y: 0 }}
                            transition={{ duration: 0.5 }}
                        >
                            <h3 className="text-4xl font-black mb-6">{screenContent[activeTab].title}</h3>
                            <p className="text-xl text-muted leading-relaxed font-medium">{screenContent[activeTab].description}</p>
                        </motion.div>

                        <motion.ul
                            key={`${activeTab}-features`}
                            className="grid sm:grid-cols-2 gap-6"
                        >
                            {screenContent[activeTab].features.map((feature, i) => (
                                <motion.li
                                    key={i}
                                    initial={{ opacity: 0, x: -10 }}
                                    animate={{ opacity: 1, x: 0 }}
                                    transition={{ delay: i * 0.1 }}
                                    className="flex items-center gap-4 text-sm font-bold text-text-muted"
                                >
                                    <div className="w-5 h-5 rounded-full bg-purple/10 flex items-center justify-center text-purple">
                                        <span className="text-[10px]">✦</span>
                                    </div>
                                    {feature}
                                </motion.li>
                            ))}
                        </motion.ul>

                        <div className="pt-8">
                            <button className="group relative px-8 py-4 bg-transparent border border-white/10 rounded-xl overflow-hidden interactive">
                                <span className="relative z-10 text-[11px] font-black uppercase tracking-[3px] group-hover:text-purple transition-colors">Learn Mechanics</span>
                                <div className="absolute inset-0 bg-white/5 translate-y-full group-hover:translate-y-0 transition-transform duration-500" />
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </section>
    );
};

export default Screens;
