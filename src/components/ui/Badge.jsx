import React from 'react';
import { cn } from '../../lib/utils';

export const Badge = ({ children, variant = 'info', className, pulsing = false }) => {
    const variants = {
        critical: 'bg-critical/10 text-critical border-critical/20',
        important: 'bg-important/10 text-important border-important/20',
        info: 'bg-info/10 text-info border-info/20',
        purple: 'bg-purple/10 text-purple border-purple/20',
    };

    const dots = {
        critical: 'bg-critical',
        important: 'bg-important',
        info: 'bg-info',
        purple: 'bg-purple',
    };

    return (
        <span className={cn(
            'inline-flex items-center gap-1.5 px-2.5 py-0.5 rounded-full text-[11px] font-medium tracking-wider uppercase border',
            variants[variant],
            className
        )}>
            {pulsing && (
                <span className={cn('w-1.5 h-1.5 rounded-full animate-blink', dots[variant])} />
            )}
            {children}
        </span>
    );
};
