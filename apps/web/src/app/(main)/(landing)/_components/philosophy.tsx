import { getProductName } from '@/config/project';
import { InView } from './in-view';
import { SectionHeading } from './section-heading';

const leftOut = [
  { name: 'Accounts', reason: 'No sign-in, no team, no login screen before your shell.' },
  { name: 'Telemetry', reason: 'Nothing is sent about you. Your history stays on your Mac.' },
  { name: 'Cloud sync', reason: 'One network call: a check for updates, at launch and daily.' },
  { name: 'AI by default', reason: 'Your terminal runs your commands. Bring your own agent.' },
  { name: 'Background work', reason: 'No timers, no polling. Idle means idle.' },
  { name: 'Plugins', reason: 'Settings are a tab and one plain file, not an extension system.' },
  { name: 'Splash screens', reason: 'No spinners and no “what’s new” pop-ups at launch.' },
  { name: 'Ports', reason: 'Written in Swift and AppKit for macOS, not ported from elsewhere.' },
];

/** What Zeph leaves out; the names are struck through when the list comes on screen. */
export function Philosophy() {
  const name = getProductName();

  return (
    <section
      aria-labelledby="philosophy"
      className="relative border-y border-border bg-[linear-gradient(180deg,oklch(1_0_0/0.015),transparent)]"
    >
      <div className="mx-auto grid max-w-6xl gap-14 px-6 py-24 md:py-32 lg:grid-cols-[1fr_1.15fr]">
        <SectionHeading
          id="philosophy"
          label="Philosophy"
          title="Fast because of what it leaves out."
        >
          A terminal gets heavy from its extras, not its language. {name} keeps the layout and drops
          the weight. Every feature is timed before it ships: if typing gets slower, it does not
          ship.
        </SectionHeading>

        <InView>
          <ul className="divide-y divide-border border-y border-border">
            {leftOut.map((item, index) => (
              <li
                key={item.name}
                className="grid grid-cols-1 gap-1 py-4 sm:grid-cols-[11rem_1fr] sm:gap-6"
              >
                <span className="relative w-fit text-[15px] font-medium text-foreground">
                  {item.name}
                  <span
                    aria-hidden="true"
                    className="strike absolute inset-x-[-3px] top-[55%] h-0.5 rounded-full origin-left bg-brand"
                    style={{ transitionDelay: `${index * 70}ms` }}
                  />
                </span>
                <span className="text-[15px] text-muted-foreground">{item.reason}</span>
              </li>
            ))}
          </ul>
        </InView>
      </div>
    </section>
  );
}
