import React from 'react';

export const Marquee = ({ items }) => {
    return (
        <div className="w-full bg-purple/10 border-y border-purple/10 py-3 overflow-hidden whitespace-nowrap group hover:bg-purple/15 transition-colors duration-500">
            <div className="flex animate-marquee group-hover:[animation-play-state:paused]">
                {[...items, ...items].map((item, i) => (
                    <span key={i} className="flex items-center mx-8 text-[11px] font-bold uppercase tracking-[2px] text-purple-light">
                        <span className="w-1.5 h-1.5 rounded-full bg-purple mr-3 shadow-[0_0_8px_#8B5CF6]" />
                        {item}
                    </span>
                ))}
            </div>
        </div>
    );
};
