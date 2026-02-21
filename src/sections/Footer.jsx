import React from 'react';

const Footer = () => {
    return (
        <footer className="relative z-10 pt-32 pb-16 bg-bg overflow-hidden border-t border-white/5">
            {/* Decorative Gradient */}
            <div className="absolute bottom-0 left-0 right-0 h-[300px] bg-gradient-to-t from-purple/10 to-transparent pointer-events-none" />

            <div className="section-container">
                <div className="flex flex-col items-center text-center">
                    <div className="mb-12 group cursor-pointer">
                        <h2 className="text-6xl md:text-8xl font-black tracking-[-0.05em] uppercase hover:text-gradient transition-all duration-700">
                            PING<span className="text-purple">WISE</span>
                        </h2>
                    </div>

                    <p className="text-xl md:text-2xl font-medium text-muted max-w-2xl mb-16 leading-relaxed">
                        Designed with a human-first approach.<br />
                        Turning digital noise into meaningful action.
                    </p>

                    <div className="flex flex-wrap justify-center gap-12 mb-20">
                        {['Problem', 'Screens', 'Flow', 'Abstract'].map((link) => (
                            <a
                                key={link}
                                href={`#${link.toLowerCase()}`}
                                className="text-xs font-black uppercase tracking-[4px] text-muted hover:text-purple transition-all interactive"
                            >
                                {link}
                            </a>
                        ))}
                    </div>

                    <div className="w-full h-[1px] bg-white/5 mb-12" />

                    <div className="w-full flex flex-col md:flex-row items-center justify-between gap-8">
                        <div className="flex items-center gap-4">
                            <span className="text-[10px] font-bold text-muted/60 uppercase tracking-widest">
                                Smart Notification Management
                            </span>
                        </div>

                        <div className="text-[10px] font-bold text-muted/40 uppercase tracking-[2px]">
                            \u00a9 2026 PINGWISE SYSTEM \u00b7 BEYOND DIGITAL NOISE
                        </div>
                    </div>
                </div>
            </div>
        </footer>
    );
};

export default Footer;
