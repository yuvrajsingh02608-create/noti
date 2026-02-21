import React from 'react';
import Navbar from './sections/Navbar';
import Hero from './sections/Hero';
import Stats from './sections/Stats';
import Problem from './sections/Problem';
import Screens from './sections/Screens';
import UserFlow from './sections/UserFlow';
import Footer from './sections/Footer';
import AIIntelligence from './sections/AIIntelligence';
import Abstract from './sections/Abstract';
import { GlobalEffects } from './components/effects/GlobalEffects';
import { Marquee } from './components/ui/Marquee';

function App() {
    const marqueeItems = [
        "Smart Prioritization", "AI-Powered Escalation", "Zero Notification Fatigue",
        "Human-First Design", "Context-Aware Alerts", "Feedback Loop Tracking"
    ];

    return (
        <div className="min-h-screen">
            <GlobalEffects />
            <Navbar />
            <div className="pt-20">
                <Marquee items={marqueeItems} />
            </div>
            <main>
                <Hero />
                <Stats />
                <Problem />
                <Screens />
                <UserFlow />
                <AIIntelligence />
                <Abstract />
            </main>
            <Footer />
        </div>
    );
}

export default App;
