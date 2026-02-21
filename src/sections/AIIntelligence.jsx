import React from 'react';
import { motion } from 'framer-motion';

const ContextPill = ({ label, active, color }) => (
    <motion.div
        animate={{
            borderColor: active ? color : 'rgba(255,255,255,0.06)',
            backgroundColor: active ? `${color}10` : 'rgba(13,13,20,0.5)',
            scale: active ? 1.05 : 1
        }}
        className={`px-6 py-3 rounded-full border text-xs font-black uppercase tracking-widest mb-4 flex items-center gap-3 transition-shadow duration-500 ${active ? 'shadow-[0_0_20px_rgba(255,255,255,0.1)]' : ''}`}
    >
        <div className={`w-2 h-2 rounded-full ${active ? 'animate-pulse' : ''}`} style={{ backgroundColor: active ? color : '#6B7280' }} />
        <span style={{ color: active ? '#F0F0FF' : '#6B7280' }}>{label}</span>
    </motion.div>
);

const AIIntelligence = () => {
    const [activeContext, setActiveContext] = React.useState('exam');

    React.useEffect(() => {
        const timer = setInterval(() => {
            setActiveContext(prev => prev === 'exam' ? 'salary' : prev === 'salary' ? 'medical' : 'exam');
        }, 4000);
        return () => clearInterval(timer);
    }, []);

    const contexts = [
        { id: 'exam', label: '\u{1F4C5} Exam Week', color: '#8B5CF6' },
        { id: 'salary', label: '\u{1F4B0} Salary Day', color: '#10B981' },
        { id: 'medical', label: '\u{1F3E5} Medical Apt', color: '#FF3B30' }
    ];

    return (
        <section className="section-container">
            <div className="grid lg:grid-cols-2 gap-20 items-center">
                <div>
                    <span className="text-purple font-bold tracking-[0.2em] uppercase text-xs mb-6 block">Context-Aware AI</span>
                    <h2 className="text-5xl md:text-6xl font-black mb-8 leading-tight">
                        Gets smarter<br />every day.
                    </h2>
                    <p className="text-xl text-muted font-medium leading-relaxed max-w-xl mb-8">
                        The system learns your routines, habits, and environmental context. It doesn't just manage notifications; it understands your life.
                    </p>
                    <div className="space-y-4">
                        <div className="flex items-center gap-4 py-4 border-b border-white/5">
                            <div className="w-1.5 h-1.5 rounded-full bg-purple" />
                            <p className="text-sm font-bold text-text">Salary day near? Bank alerts automatically rise.</p>
                        </div>
                        <div className="flex items-center gap-4 py-4 border-b border-white/5">
                            <div className="w-1.5 h-1.5 rounded-full bg-purple" />
                            <p className="text-sm font-bold text-text">Exam week? Academic deadlines take center stage.</p>
                        </div>
                    </div>
                </div>

                <div className="relative p-10 glass-card bg-surface2/30 border-white/5 overflow-hidden">
                    <div className="absolute top-0 right-0 p-4">
                        <span className="text-[10px] font-black text-purple/40 uppercase tracking-[3px]">Visualization 01</span>
                    </div>

                    <div className="mb-12">
                        <h4 className="text-[11px] font-black text-muted uppercase tracking-[4px] mb-8">Active Context Loop</h4>
                        <div className="flex flex-col items-start">
                            {contexts.map(ctx => (
                                <ContextPill
                                    key={ctx.id}
                                    label={ctx.label}
                                    active={activeContext === ctx.id}
                                    color={ctx.color}
                                />
                            ))}
                        </div>
                    </div>

                    <div className="p-8 glass-card bg-bg/50 border-white/5">
                        <div className="flex items-center justify-between mb-8">
                            <span className="text-[10px] font-black text-muted uppercase tracking-[2px]">Priority Dynamics</span>
                            <span className="text-[10px] font-black text-purple-light uppercase animate-pulse">Analyzing...</span>
                        </div>

                        <div className="space-y-6">
                            {[
                                { label: "Academic", val: activeContext === 'exam' ? 95 : 30 },
                                { label: "Financial", val: activeContext === 'salary' ? 95 : 20 },
                                { label: "Medical", val: activeContext === 'medical' ? 95 : 40 }
                            ].map((item, i) => (
                                <div key={i}>
                                    <div className="flex justify-between text-[10px] font-bold uppercase tracking-widest mb-3">
                                        <span>{item.label}</span>
                                        <span className={item.val > 90 ? 'text-text' : 'text-muted'}>{item.val}% Score</span>
                                    </div>
                                    <div className="h-1.5 w-full bg-white/5 rounded-full overflow-hidden">
                                        <motion.div
                                            animate={{ width: `${item.val}%`, backgroundColor: item.val > 90 ? '#8B5CF6' : '#1F1F2E' }}
                                            className="h-full rounded-full transition-all duration-1000"
                                        />
                                    </div>
                                </div>
                            ))}
                        </div>
                    </div>

                    {/* Background decoration */}
                    <div className="absolute -bottom-20 -right-20 w-64 h-64 bg-purple/5 rounded-full blur-[80px]" />
                </div>
            </div>
        </section>
    );
};

export default AIIntelligence;
