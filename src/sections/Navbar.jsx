import React, { useState, useEffect } from 'react';
import { Button } from '../components/ui/Button';
import { motion } from 'framer-motion';

const Navbar = () => {
    const [scrolled, setScrolled] = useState(false);

    useEffect(() => {
        const handleScroll = () => setScrolled(window.scrollY > 20);
        window.addEventListener('scroll', handleScroll);
        return () => window.removeEventListener('scroll', handleScroll);
    }, []);

    return (
        <nav className={`fixed top-0 left-0 right-0 z-50 transition-all duration-500 ${scrolled ? 'bg-bg/80 backdrop-blur-2xl py-3 border-b border-white/5 shadow-[0_8px_32px_rgba(0,0,0,0.4)]' : 'bg-transparent py-6'
            }`}>
            <div className="max-w-7xl mx-auto px-6 lg:px-8 flex items-center justify-between">
                <div className="flex items-center gap-2 group cursor-pointer">
                    <span className="text-2xl font-heading font-black tracking-[-0.05em] text-text uppercase">
                        PING<span className="text-gradient">WISE</span>
                        <span className="inline-block w-1.5 h-1.5 rounded-full bg-critical animate-blink ml-1" />
                    </span>
                </div>

                <div className="hidden md:flex items-center gap-10">
                    {['Problem', 'Screens', 'Flow', 'Abstract'].map((item) => (
                        <a
                            key={item}
                            href={`#${item.toLowerCase()}`}
                            className="text-[11px] font-bold uppercase tracking-[2px] text-muted hover:text-purple-light transition-colors relative group py-2"
                        >
                            {item}
                            <span className="absolute bottom-0 left-0 w-0 h-[1px] bg-purple-light transition-all duration-300 group-hover:w-full" />
                        </a>
                    ))}
                </div>

                <div className="flex items-center gap-6">
                    <Button variant="primary" className="px-6 py-2.5 bg-gradient-to-r from-purple to-purple-light border-none shadow-[0_0_20px_rgba(139,92,246,0.2)]">
                        Get Early Access →
                    </Button>
                </div>
            </div>
        </nav>
    );
};

export default Navbar;
