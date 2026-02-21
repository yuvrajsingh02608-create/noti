import React from 'react';
import { Badge } from './Badge';
import { cn } from '../../lib/utils';

export const NotificationCard = ({
    priority = 'info',
    title,
    subtitle,
    time,
    className,
    icon: Icon
}) => {
    const glowStyles = {
        critical: 'hover:shadow-[0_0_20px_rgba(255,59,48,0.15)]',
        important: 'hover:shadow-[0_0_20px_rgba(255,149,0,0.15)]',
        info: 'hover:shadow-[0_0_20px_rgba(142,142,147,0.15)]',
    };

    return (
        <div className={cn(
            'glass-card p-4 transition-all duration-500 hover:-translate-y-1',
            glowStyles[priority],
            className
        )}>
            <div className="flex items-start justify-between gap-4">
                <div className="flex gap-4">
                    <div className={cn(
                        'flex-shrink-0 w-10 h-10 rounded-full flex items-center justify-center',
                        priority === 'critical' ? 'bg-critical/20' :
                            priority === 'important' ? 'bg-important/20' : 'bg-info/20'
                    )}>
                        {Icon && <Icon size={20} className={
                            priority === 'critical' ? 'text-critical' :
                                priority === 'important' ? 'text-important' : 'text-info'
                        } />}
                    </div>
                    <div>
                        <div className="flex items-center gap-2 mb-1">
                            <Badge variant={priority} pulsing={priority === 'critical'}>
                                {priority}
                            </Badge>
                            {time && <span className="text-[10px] text-text-muted">{time}</span>}
                        </div>
                        <h4 className="text-sm font-medium text-text">{title}</h4>
                        <p className="text-xs text-text-muted mt-1">{subtitle}</p>
                    </div>
                </div>
            </div>
        </div>
    );
};
