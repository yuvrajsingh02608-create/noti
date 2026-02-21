import React from 'react';
import { motion } from 'framer-motion';
import { cn } from '../../lib/utils';

export const PhoneMockup = ({ children, className, floating = true }) => {
    return (
        <motion.div
            animate={floating ? { translateY: [0, -20, 0] } : {}}
            transition={floating ? { duration: 6, repeat: Infinity, ease: "easeInOut" } : {}}
            className={cn(
                "relative w-[320px] h-[640px] glass-card border-white/10 overflow-hidden shadow-[0_50px_100px_-20px_rgba(0,0,0,0.5)]",
                className
            )}
        >
            {/* Notch */}
            <div className="absolute top-0 left-1/2 -translate-x-1/2 w-32 h-6 bg-background rounded-b-2xl z-20 border-x border-b border-white/5" />

            {/* Content */}
            <div className="relative h-full pt-12 p-6 flex flex-col gap-4 overflow-y-auto custom-scrollbar">
                {children}
            </div>

            {/* Reflection */}
            <div className="absolute inset-0 pointer-events-none bg-gradient-to-tr from-transparent via-white/5 to-transparent z-10" />
        </motion.div>
    );
};
