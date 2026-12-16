// From demos/proof_replay, generate the module and the adapter's types:
//   bend PROOF.bend --verdict
//   bend main.bend -o web/replay.mjs
//   tsc --allowJs --declaration --emitDeclarationOnly --outDir types web/main.js
// In TypeScript, place types/main.d.ts beside web/main.js, then:
//   import { replay } from './web/main.js';
//   const next = replay({ $: 'Idle' }, [{ $: 'Start', ticket: 1 }]);
// Bundle the entry with your app. Only the reducer is proved; this adapter
// describes its JS boundary. Use fresh nonnegative safe integers as tickets.
import App from './replay.mjs';

/** @typedef {{$: 'Idle'} | {$: 'Waiting' | 'Visible', ticket: number}} State */
/** @typedef {{$: 'Cancel'} | {$: 'Start' | 'Finish', ticket: number}} Action */
/** @typedef {{$: 'Nil'} | {$: 'Con', head: Action, tail: Actions}} Actions */

/**
 * @param {State} state
 * @param {readonly Action[]} actions
 * @returns {State}
 */
export function replay(state, actions) {
  /** @type {Actions} */
  let list = { $: 'Nil' };
  for (let i = actions.length - 1; i >= 0; i--) {
    list = { $: 'Con', head: actions[i], tail: list };
  }
  return App.replay(list, state);
}
