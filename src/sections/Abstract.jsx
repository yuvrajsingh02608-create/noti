import React, { useState } from 'react';
import { motion, AnimatePresence } from 'framer-motion';
import { ChevronDown } from 'lucide-react';

const Abstract = () => {
    const [isOpen, setIsOpen] = useState(false);

    return (
        <section id="abstract" className="section-container">
            <div className="max-w-3xl mx-auto flex flex-col items-center">
                <button
                    onClick={() => setIsOpen(!isOpen)}
                    className="group flex flex-col items-center mb-12 interactive"
                >
                    <span className="text-purple font-black tracking-[0.3em] uppercase text-[10px] mb-6 block group-hover:text-purple-light transition-colors">Philosophy</span>
                    <h2 className="text-4xl font-black mb-8 group-hover:text-gradient">Read the Abstract</h2>
                    <motion.div
                        animate={{ y: [0, 5, 0], rotate: isOpen ? 180 : 0 }}
                        transition={{ duration: 2, repeat: Infinity }}
                        className="w-12 h-12 rounded-full border border-white/10 flex items-center justify-center text-muted group-hover:border-purple/30 group-hover:text-purple transition-colors"
                    >
                        <ChevronDown size={20} />
                    </motion.div>
                </button>

                <AnimatePresence>
                    {isOpen && (
                        <motion.div
                            initial={{ height: 0, opacity: 0 }}
                            animate={{ height: "auto", opacity: 1 }}
                            exit={{ height: 0, opacity: 0 }}
                            transition={{ duration: 0.8, ease: [0.16, 1, 0.3, 1] }}
                            className="overflow-hidden"
                        >
                            <div className="p-12 glass-card border-purple/10 bg-surface2/20 border-l-4 border-l-purple relative">
                                <div className="absolute top-6 right-8 text-6xl font-serif text-white/[0.03] pointer-events-none">"</div>
                                <div className="prose prose-invert max-w-none font-medium text-muted leading-[1.8] space-y-8">
                                    <p className="text-lg text-text/80">
                                        In an era of digital abundance, our most precious resource—human attention—is being commoditized and exploited. The modern notification system, largely unchanged for over a decade, operates on a binary model of delivery that ignores the complex reality of human context and cognitive load.
                                    </p>
                                    <p>
                                        PINGWISE represents a fundamental paradigm shift. We move away from simple delivery toward a model of atmospheric awareness. By leveraging context-aware AI, the system acknowledges that a notification's value is not static; it is a dynamic variable defined by the user's current environment, past behaviors, and upcoming responsibilities.
                                    </p>
                                    <p>
                                        Through high-fidelity prioritization and intelligent escalation loops, we eliminate 'junk' notification fatigue while ensuring that critical, time-sensitive information never goes unnoticed. Our goal is not just to deliver updates, but to provide clarity and peace of mind.
                                    </p>
                                    <p>
                                        This is the human-first approach to information management. Turning digital noise into meaningful action, one notification at a time.
                                    </p>
                                </div>
                            </div>
                        </motion.div>
                    )}
                </AnimatePresence>
            </div>
        </section>
    );
};

export default Abstract;
