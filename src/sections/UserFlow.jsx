import React, { useRef } from 'react';
import { motion, useScroll, useSpring } from 'framer-motion';

const FlowStep = ({ number, title, text, index }) => (
    <motion.div
        initial={{ opacity: 0, y: 30 }}
        whileInView={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.8, delay: index * 0.1 }}
        viewport={{ once: true }}
        className="relative flex flex-col items-center text-center px-4"
    >
        <div className="w-16 h-16 rounded-full border-2 border-purple/30 bg-bg flex items-center justify-center mb-8 relative z-10 group-hover:border-purple transition-colors duration-500 shadow-[0_0_20px_rgba(139,92,246,0.1)]">
            <span className="text-xl font-black text-text group-hover:text-purple-light transition-colors">{number}</span>
            <div className="absolute inset-[2px] rounded-full border border-purple/10 animate-pulse-slow" />
        </div>
        <h4 className="text-sm font-black uppercase tracking-widest mb-3">{title}</h4>
        <p className="text-[11px] text-muted font-medium leading-relaxed max-w-[120px]">{text}</p>
    </motion.div>
);

const UserFlow = () => {
    const containerRef = useRef(null);
    const { scrollYProgress } = useScroll({
        target: containerRef,
        offset: ["start center", "end center"]
    });

    const scaleX = useSpring(scrollYProgress, {
        stiffness: 100,
        damping: 30,
        restDelta: 0.001
    });

    const steps = [
        { title: "Notification", text: "Enters the intelligent system layer." },
        { title: "AI Analysis", text: "Priority score assigned via context." },
        { title: "Categorized", text: "User sees focused, grouped alerts." },
        { title: "Action", text: "One-tap: Act, Snooze, or Mark Done." },
        { title: "Tracking", text: "Outcome monitored for feedback." },
        { title: "Learning", text: "AI adapts to behavioral context." }
    ];

    return (
        <section id="flow" className="bg-surface/30 border-y border-white/5 py-32 overflow-hidden" ref={containerRef}>
            <div className="section-container">
                <div className="text-center mb-32">
                    <span className="text-purple font-bold tracking-[0.2em] uppercase text-xs mb-6 px-4 py-2 border border-purple/20 rounded-full bg-purple/5">The Engine</span>
                    <h2 className="text-5xl md:text-6xl font-black">User Flow</h2>
                </div>

                <div className="relative">
                    {/* Connecting Line Backdrop */}
                    <div className="hidden lg:block absolute top-8 left-[8.33%] right-[8.33%] h-[2px] bg-white/5 z-0" />

                    {/* Animated Progress Line */}
                    <motion.div
                        className="hidden lg:block absolute top-8 left-[8.33%] right-[8.33%] h-[2px] bg-gradient-to-r from-purple via-purple-light to-critical z-0 origin-left"
                        style={{ scaleX }}
                    />

                    <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-6 gap-y-16 relative z-10">
                        {steps.map((step, index) => (
                            <FlowStep
                                key={index}
                                index={index}
                                number={index + 1}
                                title={step.title}
                                text={step.text}
                            />
                        ))}
                    </div>
                </div>

                <motion.div
                    initial={{ opacity: 0 }}
                    whileInView={{ opacity: 1 }}
                    className="mt-32 p-8 glass-card border-purple/20 bg-purple/5 text-center max-w-2xl mx-auto"
                >
                    <p className="text-xs font-bold text-muted uppercase tracking-[4px]">
                        Context shifts: <span className="text-text">Salary Day</span> → Bank lead · <span className="text-text">Exam Week</span> → Academy lead
                    </p>
                </motion.div>
            </div>
        </section>
    );
};

export default UserFlow;
