import React from 'react';
import { motion } from 'framer-motion';
import { cn } from '../../lib/utils';

export const Tabs = ({ tabs, activeTab, onTabChange }) => {
    return (
        <div className="flex flex-wrap gap-2 p-1.5 glass-card border-white/5 bg-white/5">
            {tabs.map((tab) => {
                const isActive = activeTab === tab.id;
                return (
                    <button
                        key={tab.id}
                        onClick={() => onTabChange(tab.id)}
                        className={cn(
                            "relative px-4 py-2 text-sm font-medium transition-colors duration-200 rounded-lg outline-none",
                            isActive ? "text-text" : "text-text-muted hover:text-text/80"
                        )}
                    >
                        {isActive && (
                            <motion.div
                                layoutId="active-tab"
                                className="absolute inset-0 bg-purple/20 border border-purple/30 rounded-lg"
                                transition={{ type: "spring", bounce: 0.2, duration: 0.6 }}
                            />
                        )}
                        <span className="relative z-10">{tab.label}</span>
                    </button>
                );
            })}
        </div>
    );
};
