import {test} from 'node:test';import assert from 'node:assert/strict';import {classifySnapshot,briefSettings} from './src/collaboration.mjs';
test('clean client receives latest saved server changes',()=>assert.equal(classifySnapshot({revision:1},{revision:1},{revision:2}),'accept'));
test('unsaved draft survives unchanged remote snapshot',()=>assert.equal(classifySnapshot({body:'draft'},{body:'saved'},{body:'saved'}),'keep-local'));
test('conflicting remote change preserves local draft and pauses saving',()=>assert.equal(classifySnapshot({body:'local'},{body:'saved'},{body:'remote'}),'conflict'));
test('final pasted asset is distinct from generated prompt',()=>assert.deepEqual(briefSettings({Goal:'test','Final asset':'reviewed',Sources:'FAQ'}),{Goal:'test',Sources:'FAQ'}));
