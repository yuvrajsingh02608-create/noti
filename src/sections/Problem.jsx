import React from 'react';
import { motion } from 'framer-motion';
import { Bell, Brain, RefreshCw } from 'lucide-react';

const ProblemCard = ({ number, title, text, icon: Icon, color, index }) => (
    <motion.div
        initial={{ opacity: 0, x: 20 }}
        whileInView={{ opacity: 1, x: 0 }}
        transition={{ duration: 0.6, delay: index * 0.15 }}
        viewport={{ once: true }}
        className="relative group p-8 glass-card bg-surface/40 hover:bg-surface/60 transition-all duration-500 overflow-hidden"
    >
        {/* Background Number */}
        <div className="absolute top-0 right-4 text-9xl font-black text-white/[0.02] translate-y-[-20%] pointer-events-none group-hover:text-white/[0.04] transition-colors duration-700">
            {number}
        </div>

        <div className={`w-12 h-12 rounded-xl flex items-center justify-center mb-6 text-white shadow-lg ${color === 'red' ? 'bg-critical shadow-critical/20' :
            color === 'amber' ? 'bg-important shadow-important/20' :
                'bg-purple shadow-purple/20'
            }`}>
            <Icon size={24} />
        </div>

        <h3 className="text-xl font-bold mb-4 group-hover:text-purple-light transition-colors">{title}</h3>
        <p className="text-muted leading-relaxed font-medium text-sm">{text}</p>

        {/* Animated bottom border */}
        <div className="absolute bottom-0 left-0 w-0 h-[2px] bg-gradient-to-r from-purple to-critical transition-all duration-700 group-hover:w-full" />
    </motion.div>
);

const Problem = () => {
    return (
        <section id="problem" className="section-container">
            <div className="grid lg:grid-cols-2 gap-20 items-center">
                <div>
                    <span className="text-purple font-bold tracking-[0.2em] uppercase text-xs mb-6 block">The Problem</span>
                    <h2 className="text-5xl md:text-6xl font-black leading-tight mb-8">
                        Notifications<br />are broken.
                    </h2>
                    <div className="space-y-6 text-lg text-muted font-medium max-w-xl">
                        <p>Our digital lives are flooded with unnecessary noise. Critical alerts are buried under promotional spam, and the constant barrage of pings creates a state of perpetual mental fatigue.</p>
                        <p>PINGWISE was built to restore balance—providing a human-first notification layer that understands value, urgency, and context.</p>
                    </div>
                </div>

                <div className="space-y-6">
                    <ProblemCard
                        number="01"
                        index={0}
                        icon={Bell}
                        color="red"
                        title="Signal Lost in Noise"
                        text="Critical alerts drown in promotions. Everything looks equally important, causing you to miss what actually matters."
                    />
                    <ProblemCard
                        number="02"
                        index={1}
                        icon={Brain}
                        color="amber"
                        title="Mental Overload"
                        text="Constant buzzing forces frequent attention-switching. Over time, users develop notification blindness and ignore everything."
                    />
                    <ProblemCard
                        number="03"
                        index={2}
                        icon={RefreshCw}
                        color="purple"
                        title="No Feedback Loop"
                        text="Once delivered, systems assume the job is done. There's no follow-up if an action is missed, leading to lost opportunities."
                    />
                </div>
            </div>
        </section>
    );
};

export default Problem;
