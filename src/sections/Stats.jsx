import React, { useState, useEffect } from 'react';
import { motion, useInView } from 'framer-motion';

const CountUp = ({ value, suffix = "" }) => {
    const [count, setCount] = useState(0);
    const ref = React.useRef(null);
    const isInView = useInView(ref, { once: true, amount: 0.5 });

    useEffect(() => {
        if (isInView) {
            let start = 0;
            const end = parseInt(value);
            const duration = 2000;
            let startTime = null;

            const animate = (currentTime) => {
                if (!startTime) startTime = currentTime;
                const progress = Math.min((currentTime - startTime) / duration, 1);
                setCount(Math.floor(progress * end));
                if (progress < 1) {
                    requestAnimationFrame(animate);
                }
            };
            requestAnimationFrame(animate);
        }
    }, [isInView, value]);

    return <span ref={ref}>{count}{suffix}</span>;
};

const Stats = () => {
    const stats = [
        { label: "Priority Tiers", value: "3", suffix: "\u00d7" },
        { label: "Weekly Action Rate", value: "82", suffix: "%" },
        { label: "Core Screens", value: "5", suffix: "" },
        { label: "Missed Critical Alerts", value: "0", suffix: "" },
    ];

    return (
        <section className="bg-surface2/50 border-y border-white/5 py-16 relative z-10 overflow-hidden">
            <div className="max-w-7xl mx-auto px-6 lg:px-8">
                <div className="grid grid-cols-2 lg:grid-cols-4 divide-x divide-white/5">
                    {stats.map((stat, i) => (
                        <motion.div
                            key={i}
                            initial={{ opacity: 0, y: 20 }}
                            whileInView={{ opacity: 1, y: 0 }}
                            transition={{ delay: i * 0.1 }}
                            viewport={{ once: true }}
                            className="flex flex-col items-center justify-center p-8 group hover:bg-white/[0.02] transition-colors"
                        >
                            <div className="text-4xl md:text-5xl font-black text-gradient mb-2">
                                <CountUp value={stat.value} suffix={stat.suffix} />
                            </div>
                            <div className="text-[10px] font-bold uppercase tracking-[2px] text-muted group-hover:text-purple-light transition-colors">
                                {stat.label}
                            </div>
                            {/* Glow underline */}
                            <div className="w-0 h-[1px] bg-purple-light/50 group-hover:w-1/2 transition-all duration-700 mt-4 blur-[1px]" />
                        </motion.div>
                    ))}
                </div>
            </div>
        </section>
    );
};

export default Stats;
