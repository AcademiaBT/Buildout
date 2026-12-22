import {test} from 'node:test';import assert from 'node:assert/strict';import {summarize} from './src/analytics.mjs';
test('empty overview',()=>assert.deepEqual(summarize([]),{monthly:0,annual:0,assisted:0,saved:0,unknown:0}));
test('aggregate and missing values',()=>assert.deepEqual(summarize([{scenario_values:{minutes:60,rounds:2,people:2,efficiency:50},process_steps:[{ai:true},{ai:false}]},{scenario_values:null}]),{monthly:4,annual:48,assisted:2,saved:1,unknown:1}));
