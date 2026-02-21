import React from 'react';
import { cn } from '../../lib/utils';

export const Button = ({ children, variant = 'primary', className, ...props }) => {
    const variants = {
        primary: 'bg-purple text-text hover:bg-purple/90',
        critical: 'bg-critical text-text hover:bg-critical/90',
        ghost: 'bg-transparent border border-border text-text-muted hover:text-text hover:border-purple/50',
        subtle: 'bg-surface border border-border text-text hover:border-purple/30',
    };

    return (
        <button
            className={cn(
                'inline-flex items-center justify-center gap-2 px-6 py-2.5 rounded-xl text-sm font-medium transition-all duration-300 btn-hover',
                variants[variant],
                className
            )}
            {...props}
        >
            {children}
        </button>
    );
};
