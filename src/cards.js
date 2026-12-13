// The 22 Major Arcana: minimalist line art (100x100 viewBox) + short readings.
const CARDS = [
  {
    num: '0', name: 'The Fool',
    kw: 'beginnings · trust · leap',
    desc: 'A fresh start. Step forward with open eyes and a light heart.',
    love: 'A new spark, or a chance to meet someone without expectations.',
    career: 'Take the risk. A new path or project is worth starting.',
    self: 'Trust your instincts and let yourself be a beginner.',
    other: 'Something new is arriving. Meet it with curiosity.',
    art: '<circle cx="68" cy="28" r="10"/><path d="M10 80h42v14"/><circle cx="34" cy="52" r="7"/><path d="M34 59v14M34 64l-9 6M34 64l9-5"/>'
  },
  {
    num: 'I', name: 'The Magician',
    kw: 'will · skill · focus',
    desc: 'You already hold the tools you need. Turn intention into action.',
    love: 'Be intentional. Say clearly what you want and show it.',
    career: 'Your skills are enough. Make the move and use them well.',
    self: 'Your power is in your focus, so aim it.',
    other: 'The resources are there. Gather them and begin.',
    art: '<path d="M30 50C30 35 50 35 50 50S70 65 70 50 50 35 50 50 30 65 30 50z"/><path d="M50 12v14M44 19h12M50 74v14"/>'
  },
  {
    num: 'II', name: 'The High Priestess',
    kw: 'intuition · mystery · stillness',
    desc: 'Not everything is visible yet. Listen inward and wait.',
    love: 'Feelings run deep and unspoken. Pay attention to what is not said.',
    career: 'Information is still hidden. Observe before you commit.',
    self: 'Your inner voice knows. Make quiet room to hear it.',
    other: 'The answer will surface in its own time. Be still.',
    art: '<path d="M60 20A30 30 0 1 0 60 80 24 24 0 1 1 60 20z"/><path d="M18 20v66M82 20v66"/>'
  },
  {
    num: 'III', name: 'The Empress',
    kw: 'abundance · care · growth',
    desc: 'Nurture what matters and let it grow. Comfort and creativity flow.',
    love: 'Warmth, affection and devotion. Love that feeds you.',
    career: 'Steady growth. Creative work bears fruit.',
    self: 'Take care of yourself the way you would someone you love.',
    other: 'Conditions are fertile. Tend them patiently.',
    art: '<circle cx="50" cy="36" r="18"/><path d="M50 54v32M37 72h26"/>'
  },
  {
    num: 'IV', name: 'The Emperor',
    kw: 'structure · authority · stability',
    desc: 'Build a solid foundation. Discipline and clear boundaries protect you.',
    love: 'Seek stability and commitment. Set honest boundaries.',
    career: 'Lead with structure. Plans and order get results.',
    self: 'Take charge of your own life and routines.',
    other: 'Rules and planning will serve you better than improvising.',
    art: '<path d="M28 84V34h44v50M28 56h44M36 22l14 12 14-12"/>'
  },
  {
    num: 'V', name: 'The Hierophant',
    kw: 'tradition · guidance · belief',
    desc: 'Learn from established wisdom or a trusted teacher.',
    love: 'Commitment, shared values, or a relationship with tradition.',
    career: 'Follow proven methods. A mentor can help.',
    self: 'Examine the beliefs you live by. Keep the ones that fit.',
    other: 'The conventional route is sound here.',
    art: '<path d="M50 14v72M40 28h20M34 44h32M28 60h44"/>'
  },
  {
    num: 'VI', name: 'The Lovers',
    kw: 'union · choice · alignment',
    desc: 'A meaningful choice about connection and values.',
    love: 'Deep connection and honest choice. Be true to what you feel.',
    career: 'A partnership or a decision that must match your values.',
    self: 'Align what you do with what you believe.',
    other: 'A choice is near. Choose from your values, not fear.',
    art: '<circle cx="36" cy="50" r="22"/><circle cx="64" cy="50" r="22"/>'
  },
  {
    num: 'VII', name: 'The Chariot',
    kw: 'drive · control · victory',
    desc: 'Momentum through determination. Steer opposing forces together.',
    love: 'Push past hesitation, but do not steamroll anyone.',
    career: 'Strong progress. Stay focused and win through persistence.',
    self: 'Willpower carries you. Keep your hands on the reins.',
    other: 'Move forward with confidence and direction.',
    art: '<circle cx="50" cy="58" r="26"/><circle cx="50" cy="58" r="5"/><path d="M50 32v52M24 58h52M32 40l36 36M68 40L32 76M32 18h36"/>'
  },
  {
    num: 'VIII', name: 'Strength',
    kw: 'courage · patience · compassion',
    desc: 'Quiet strength over force. Gentleness tames what pressure cannot.',
    love: 'Patience and tenderness heal tension.',
    career: 'Stay calm under pressure. Steady effort wins.',
    self: 'You are tougher than you think. Be kind to yourself too.',
    other: 'Meet the challenge with composure, not aggression.',
    art: '<path d="M30 28c0-9 10-9 14 0s14 9 14 0c0-9-10-9-14 0s-14 9-14 0z" transform="translate(6 0)"/><circle cx="50" cy="64" r="22"/><path d="M42 62h.1M58 62h.1M42 72q8 6 16 0"/>'
  },
  {
    num: 'IX', name: 'The Hermit',
    kw: 'solitude · reflection · insight',
    desc: 'Step back and look inward. A small light is enough to find the way.',
    love: 'Time alone to know what you want before deciding.',
    career: 'Focus, research and deep work. Avoid noise.',
    self: 'Solitude is useful right now. Seek your own answers.',
    other: 'Slow down and reflect before choosing.',
    art: '<rect x="36" y="38" width="28" height="36" rx="3"/><path d="M42 38v-8h16v8M50 50v12M44 56h12M72 30v58"/>'
  },
  {
    num: 'X', name: 'Wheel of Fortune',
    kw: 'cycles · change · fate',
    desc: 'Things turn. A shift is underway and luck is moving.',
    love: 'A turning point. What rises will fall, and then rise again.',
    career: 'A change of circumstances. Adapt and ride it.',
    self: 'You are in a cycle. Accept the season you are in.',
    other: 'Change is coming that you cannot fully control.',
    art: '<circle cx="50" cy="50" r="32"/><circle cx="50" cy="50" r="7"/><path d="M50 18v25M50 57v25M18 50h25M57 50h25M27 27l18 18M55 55l18 18M73 27L55 45M45 55L27 73"/>'
  },
  {
    num: 'XI', name: 'Justice',
    kw: 'truth · fairness · balance',
    desc: 'Actions have consequences. Seek honesty and weigh things fairly.',
    love: 'Honesty and fairness. Give as much as you receive.',
    career: 'Fair outcomes, contracts, decisions. Be accountable.',
    self: 'Be honest with yourself about cause and effect.',
    other: 'The result will be fair. Look at the facts.',
    art: '<path d="M50 14v72M28 86h44M24 28h52M24 28l-9 28h18zM76 28l-9 28h18z"/><path d="M15 56q9 10 18 0M67 56q9 10 18 0"/>'
  },
  {
    num: 'XII', name: 'The Hanged Man',
    kw: 'pause · surrender · new view',
    desc: 'Stop pushing. Let go and see the situation from a new angle.',
    love: 'Wait, and let go of control. Look at it differently.',
    career: 'A stall that is useful. Rethink before you proceed.',
    self: 'Release what you are gripping. Perspective will shift.',
    other: 'Nothing moves yet, and that is part of the process.',
    art: '<path d="M20 18h60M50 18v28"/><circle cx="50" cy="62" r="9"/><path d="M50 46l-12 12M50 46l12 12M50 71v0"/>'
  },
  {
    num: 'XIII', name: 'Death',
    kw: 'endings · release · renewal',
    desc: 'Something ends so something else can begin. Transformation, not loss.',
    love: 'Let an old pattern or chapter close to make room.',
    career: 'A role or phase ends. A better one follows.',
    self: 'Shed the old version of you. It has done its job.',
    other: 'An ending clears the ground for a new start.',
    art: '<path d="M14 66h72M30 66a20 20 0 0 1 40 0M50 30v10M26 40l7 7M74 40l-7 7M20 78h60M30 88h40"/>'
  },
  {
    num: 'XIV', name: 'Temperance',
    kw: 'balance · patience · blend',
    desc: 'Moderation and harmony. Mix opposites patiently.',
    love: 'A gentle, balanced give and take. Slow and steady.',
    career: 'Collaborate, compromise and pace yourself.',
    self: 'Find your middle. Avoid extremes.',
    other: 'Go gradually. A blended approach works best.',
    art: '<path d="M16 26h26l-4 22H20zM58 54h26l-4 22H62z"/><path d="M34 48c0 14 32 4 32 6"/>'
  },
  {
    num: 'XV', name: 'The Devil',
    kw: 'attachment · shadow · desire',
    desc: 'Notice what binds you. Chains are often loosely held.',
    love: 'Obsession or unhealthy attachment. Ask what you cling to.',
    career: 'Golden handcuffs or burnout. You may be freer than you think.',
    self: 'Face your habits and shadows honestly. Then loosen them.',
    other: 'A temptation or a trap. Look at what has hold of you.',
    art: '<circle cx="50" cy="50" r="34"/><path d="M50 80L32.4 25.7 78.5 59.3H21.5L67.6 25.7z"/>'
  },
  {
    num: 'XVI', name: 'The Tower',
    kw: 'upheaval · truth · release',
    desc: 'A sudden shake-up knocks down what was not stable. Rebuild truer.',
    love: 'A shock reveals the truth. What falls was not solid.',
    career: 'Disruption or surprise change. Rebuild on better ground.',
    self: 'A false belief collapses. It hurts, and it frees.',
    other: 'Unexpected change is coming. Stay steady.',
    art: '<path d="M36 88V42h28v46M32 42h36M72 12L57 40h11L52 66"/>'
  },
  {
    num: 'XVII', name: 'The Star',
    kw: 'hope · healing · calm',
    desc: 'After difficulty, renewal. Hope returns and you are guided.',
    love: 'Gentle healing and openness. Believe in connection again.',
    career: 'Inspiration and a clear long-term vision.',
    self: 'Rest, recover, and trust that you are on the right path.',
    other: 'Things are improving. Keep your faith.',
    art: '<path d="M50 12v76M12 50h76M24 24l52 52M76 24L24 76"/><circle cx="50" cy="50" r="9"/>'
  },
  {
    num: 'XVIII', name: 'The Moon',
    kw: 'illusion · dreams · uncertainty',
    desc: 'Things are not fully clear. Move carefully and trust your intuition.',
    love: 'Mixed signals or hidden feelings. Do not assume.',
    career: 'Unclear details. Wait for clarity before deciding.',
    self: 'Fears and dreams are loud. Separate what is real.',
    other: 'Not everything is as it seems. Go slowly.',
    art: '<circle cx="50" cy="44" r="28"/><path d="M58 28A18 18 0 1 0 58 60 13 13 0 1 1 58 28z"/><path d="M30 86h40M38 92h24"/>'
  },
  {
    num: 'XIX', name: 'The Sun',
    kw: 'joy · clarity · success',
    desc: 'Warmth, honesty and plain good fortune. Things come to light.',
    love: 'Happiness, openness and uncomplicated affection.',
    career: 'Success and recognition. Your work shines.',
    self: 'Confidence and joy. Let yourself be seen.',
    other: 'A clear, positive outcome. Enjoy it.',
    art: '<circle cx="50" cy="50" r="15"/><path d="M50 12v14M50 74v14M12 50h14M74 50h14M23 23l10 10M67 67l10 10M77 23L67 33M33 67L23 77"/>'
  },
  {
    num: 'XX', name: 'Judgement',
    kw: 'calling · reckoning · rebirth',
    desc: 'A moment of awakening. Reflect, forgive, and answer the call.',
    love: 'Reconcile with the past, then step into something honest.',
    career: 'Time to evaluate and respond to a calling.',
    self: 'Forgive your past self and rise to who you are becoming.',
    other: 'A decisive moment calls for an honest reckoning.',
    art: '<path d="M18 58l42-18v36z"/><path d="M68 46q9 12 0 24M77 38q14 20 0 40"/>'
  },
  {
    num: 'XXI', name: 'The World',
    kw: 'completion · wholeness · arrival',
    desc: 'A cycle completes. You have arrived, so take it in.',
    love: 'Fulfilment and a sense of wholeness together.',
    career: 'A goal achieved. Celebrate, then look ahead.',
    self: 'You are complete as you are. Honor how far you came.',
    other: 'The matter comes to a satisfying close.',
    art: '<ellipse cx="50" cy="50" rx="26" ry="36"/><path d="M50 40l9 10-9 10-9-10z"/>'
  }
];
