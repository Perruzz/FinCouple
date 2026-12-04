// Test delle regole di sicurezza FinCouple sugli emulatori Firebase.
//
//   npm --prefix firebase install
//   firebase emulators:exec --project demo-fincouple --only firestore,storage "npm --prefix firebase test"
//
// Il progetto "demo-*" resta locale: nessun dato raggiunge Firebase.
import { after, before, beforeEach, describe, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Timestamp,
  collection,
  doc,
  getDoc,
  getDocs,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
  writeBatch,
} from 'firebase/firestore';
import { getBytes, ref, uploadBytes } from 'firebase/storage';

const C = 'couple-1';
const A = 'uid-anna';
const B = 'uid-luca';
const X = 'uid-estraneo';
const PA = 'p-anna';
const PB = 'p-luca';
const T = '2026-12-01T10:00:00.000Z';

let env;

before(async () => {
  // Host e porte degli emulatori arrivano dalle variabili impostate da
  // `firebase emulators:exec` (vedi firebase.json).
  env = await initializeTestEnvironment({
    projectId: 'demo-fincouple',
    firestore: {
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
    },
    storage: {
      rules: readFileSync(new URL('../storage.rules', import.meta.url), 'utf8'),
    },
  });
});

after(async () => {
  await env.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.clearStorage();
});

// ------------------------------------------------------------- costruttori
const base = (id) => ({
  id,
  couple_id: C,
  created_at: T,
  deleted_at: null,
  updated_at: serverTimestamp(),
});

const coupleDoc = (members, extra = {}) => ({
  id: C,
  name: 'Anna & Luca',
  invite_code: 'ABC234',
  split_mode: 'proportional',
  split_ratio_a_bp: 5000,
  safety_buffer_bp: 1000,
  created_by: A,
  created_at: T,
  updated_at: serverTimestamp(),
  deleted_at: null,
  members,
  ...extra,
});

const partner = (id, uid, role) => ({
  ...base(id),
  user_id: uid,
  display_name: role === 'a' ? 'Anna' : 'Luca',
  emoji: role === 'a' ? 'flower' : 'smiley',
  color_index: role === 'a' ? 0 : 1,
  role,
});

const account = (id, owner, { joint = false, visibility = 'transparent', balance = null } = {}) => ({
  ...base(id),
  owner_id: joint ? null : owner,
  is_joint: joint,
  name: `Conto ${id}`,
  type: 'checking',
  visibility: joint ? 'transparent' : visibility,
  opening_balance_cents: 100000,
  opening_date: '2026-01-01',
  color_index: 0,
  archived_at: null,
  sort_order: 0,
  balance_cache_cents: balance,
});

const tx = (id, accountId, partnerId, writer, extra = {}) => ({
  ...base(id),
  kind: 'expense',
  amount_cents: 1250,
  account_id: accountId,
  to_account_id: null,
  partner_id: partnerId,
  occurred_on: '2026-12-01',
  category: 'alimentari',
  subcategory: null,
  merchant: 'Coop',
  note: null,
  is_shared: false,
  split_mode: null,
  share_a_cents: 0,
  share_b_cents: 0,
  is_fixed: false,
  receipt_id: null,
  recurring_id: null,
  scheduled_id: null,
  goal_id: null,
  updated_by: writer,
  ...extra,
});

const goal = (id, owner, isPrivate) => ({
  ...base(id),
  owner_id: owner,
  name: `Obiettivo ${id}`,
  emoji: 'target',
  color_index: 0,
  kind: 'travel',
  target_cents: 300000,
  target_date: '2027-06-30',
  initial_saved_cents: 0,
  monthly_plan_cents: null,
  priority: 2,
  is_private: isPrivate,
  completed_at: null,
});

const recurring = (id, owner, accountId, isShared) => ({
  ...base(id),
  owner_id: owner,
  account_id: accountId,
  to_account_id: null,
  kind: 'expense',
  title: 'Abbonamento',
  amount_cents: 999,
  category: 'svago',
  subcategory: null,
  frequency: 'monthly',
  day_of_month: 5,
  start_date: '2026-01-05',
  end_date: null,
  is_shared: isShared,
  split_mode: isShared ? 'equal' : null,
  split_ratio_a_bp: null,
  is_fixed: true,
  auto_post: true,
  is_paused: false,
  reminder_days_before: 2,
});

const scheduled = (id, owner, accountId, isShared) => ({
  ...base(id),
  owner_id: owner,
  account_id: accountId,
  title: 'Assicurazione',
  category: 'auto',
  note: null,
  due_date: '2027-03-15',
  period_end: null,
  is_uncertain: false,
  amount_cents: 45000,
  min_amount_cents: null,
  max_amount_cents: null,
  status: 'planned',
  converted_transaction_id: null,
  reminder_days_before: 14,
  is_shared: isShared,
  split_mode: isShared ? 'equal' : null,
  split_ratio_a_bp: null,
});

const receipt = (id, owner, visible) => ({
  ...base(id),
  owner_id: owner,
  transaction_id: null,
  merchant: 'Coop',
  total_cents: 1250,
  purchase_date: '2026-12-01',
  category: 'alimentari',
  raw_text: 'COOP\nTOTALE 12,50',
  local_path: null,
  storage_path: null,
  warranty_months: null,
  warranty_expires_on: null,
  note: null,
  partner_visible: visible,
});

const wish = (id, addedBy, forPartner) => ({
  ...base(id),
  added_by: addedBy,
  list_type: forPartner ? 'gift' : 'wishlist',
  title: 'Cuffie',
  note: null,
  url: null,
  estimated_cents: 9900,
  priority: 2,
  for_partner_id: forPartner,
  is_done: false,
  converted_goal_id: null,
  converted_transaction_id: null,
});

const income = (id, partnerId) => ({
  ...base(id),
  partner_id: partnerId,
  series_id: id,
  label: 'Stipendio',
  kind: 'salary',
  amount_cents: 210000,
  pay_day: 27,
  account_id: null,
  has_thirteenth: true,
  thirteenth_month: 12,
  has_fourteenth: false,
  fourteenth_month: 7,
  amortize_extras: true,
  auto_post: true,
  valid_from: '2026-01-01',
  valid_to: null,
});

const holding = (id, accountId, extra = {}) => ({
  ...base(id),
  account_id: accountId,
  symbol: 'VWCE.DE',
  name: 'Vanguard FTSE All-World',
  asset_type: 'etf',
  currency: 'EUR',
  exchange: 'XETRA',
  quantity: 12.4508,
  avg_cost: 98.12,
  manual_price: null,
  ...extra,
});

const confirmation = (id, partnerId, extra = {}) => ({
  ...base(id),
  partner_id: partnerId,
  series_id: 'i-a',
  income_id: 'i-a',
  month: '2026-11-01',
  pay_date: '2026-11-27',
  expected_cents: 215000,
  amount_cents: 238000,
  account_id: 'a-tra',
  transaction_id: 'tx-salary',
  confirmed_at: T,
  ...extra,
});

const categoryBudget = (id, ownerId, { category = 'alimentari', limit = 50000, isPrivate = false } = {}) => ({
  ...base(id),
  owner_id: ownerId,
  category,
  monthly_limit_cents: limit,
  is_private: ownerId === null ? false : isPrivate,
});

const db = (uid) => env.authenticatedContext(uid).firestore();
const p = (...segments) => segments.join('/');
const cpath = (...segments) => p('couples', C, ...segments);

/** Coppia completa con dati di esempio, scritta senza regole. */
async function seedPairedCouple() {
  await env.withSecurityRulesDisabled(async (ctx) => {
    const d = ctx.firestore();
    const set = (path, data) => setDoc(doc(d, path), data);
    await set(p('couples', C), coupleDoc({ [A]: PA, [B]: PB }));
    await set(p('users', A), { couple_id: C, partner_id: PA, created_at: serverTimestamp() });
    await set(p('users', B), { couple_id: C, partner_id: PB, created_at: serverTimestamp() });
    await set(cpath('partners', PA), partner(PA, A, 'a'));
    await set(cpath('partners', PB), partner(PB, B, 'b'));
    await set(cpath('accounts', 'a-priv'), account('a-priv', PA, { visibility: 'private' }));
    await set(cpath('accounts', 'a-bal'), account('a-bal', PA, { visibility: 'balance_only', balance: 99999 }));
    await set(cpath('accounts', 'a-tra'), account('a-tra', PA, { visibility: 'transparent' }));
    await set(cpath('accounts', 'b-own'), account('b-own', PB, { visibility: 'private' }));
    await set(cpath('accounts', 'joint'), account('joint', null, { joint: true }));
    await set(cpath('accounts', 'a-priv', 'transactions', 't-priv'), tx('t-priv', 'a-priv', PA, PA));
    await set(cpath('accounts', 'a-bal', 'transactions', 't-bal'), tx('t-bal', 'a-bal', PA, PA));
    await set(cpath('accounts', 'a-tra', 'transactions', 't-tra'), tx('t-tra', 'a-tra', PA, PA));
    await set(cpath('accounts', 'joint', 'transactions', 't-joint'), tx('t-joint', 'joint', PB, PB));
    const shared = tx('t-shared', 'a-priv', PA, PA, {
      is_shared: true,
      split_mode: 'equal',
      share_a_cents: 625,
      share_b_cents: 625,
    });
    await set(cpath('accounts', 'a-priv', 'transactions', 't-shared'), shared);
    await set(cpath('shared_transactions', 't-shared'), shared);
    await set(cpath('goals', 'g-a-priv'), goal('g-a-priv', PA, true));
    await set(cpath('goals', 'g-a-pub'), goal('g-a-pub', PA, false));
    await set(cpath('goals', 'g-couple'), goal('g-couple', null, false));
    await set(cpath('recurring_rules', 'r-bal'), recurring('r-bal', PA, 'a-bal', false));
    await set(cpath('recurring_rules', 'r-tra'), recurring('r-tra', PA, 'a-tra', false));
    await set(cpath('recurring_rules', 'r-shared'), recurring('r-shared', PA, 'a-priv', true));
    await set(cpath('recurring_rules', 'r-joint'), recurring('r-joint', null, 'joint', true));
    await set(cpath('scheduled_expenses', 's-a'), scheduled('s-a', PA, 'a-tra', false));
    await set(cpath('scheduled_expenses', 's-couple'), scheduled('s-couple', null, 'joint', true));
    await set(cpath('receipts', 'rc-priv'), receipt('rc-priv', PA, false));
    await set(cpath('receipts', 'rc-vis'), receipt('rc-vis', PA, true));
    await set(cpath('wishlist_items', 'w-gift'), wish('w-gift', PA, PB));
    await set(cpath('wishlist_items', 'w-open'), wish('w-open', PA, null));
    await set(cpath('incomes', 'i-a'), income('i-a', PA));
    await set(cpath('accounts', 'a-priv', 'holdings', 'h-priv'), holding('h-priv', 'a-priv'));
    await set(cpath('accounts', 'a-bal', 'holdings', 'h-bal'), holding('h-bal', 'a-bal'));
    await set(cpath('accounts', 'a-tra', 'holdings', 'h-tra'), holding('h-tra', 'a-tra'));
    await set(cpath('accounts', 'joint', 'holdings', 'h-joint'), holding('h-joint', 'joint'));
    await set(cpath('income_confirmations', 'c-a'), confirmation('c-a', PA));
    await set(cpath('category_budgets', 'cb-couple'), categoryBudget('cb-couple', null));
    await set(cpath('category_budgets', 'cb-a-pub'), categoryBudget('cb-a-pub', PA, { category: 'ristoranti', limit: 20000, isPrivate: false }));
    await set(cpath('category_budgets', 'cb-a-priv'), categoryBudget('cb-a-priv', PA, { category: 'shopping', limit: 15000, isPrivate: true }));
  });
}

// =================================================================== pairing
describe('pairing', () => {
  test('A crea lo spazio di coppia con profilo, invito e appartenenza', async () => {
    const d = db(A);
    const batch = writeBatch(d);
    batch.set(doc(d, p('couples', C)), coupleDoc({ [A]: PA }));
    batch.set(doc(d, cpath('partners', PA)), partner(PA, A, 'a'));
    batch.set(doc(d, p('invites', 'ABC234')), {
      couple_id: C,
      created_by: A,
      created_at: serverTimestamp(),
    });
    batch.set(doc(d, p('users', A)), {
      couple_id: C,
      partner_id: PA,
      created_at: serverTimestamp(),
    });
    await assertSucceeds(batch.commit());

    // Un secondo spazio con lo stesso account non è consentito.
    const again = writeBatch(d);
    again.set(doc(d, p('couples', 'couple-2')), { ...coupleDoc({ [A]: 'p-anna-2' }), id: 'couple-2' });
    await assertFails(again.commit());
  });

  test('la coppia non può nascere con altri membri o un codice non valido', async () => {
    const d = db(A);
    await assertFails(setDoc(doc(d, p('couples', C)), coupleDoc({ [A]: PA, [B]: PB })));
    await assertFails(setDoc(doc(d, p('couples', C)), coupleDoc({ [A]: PA }, { invite_code: 'OO0011' })));
  });

  async function seedInvite() {
    await env.withSecurityRulesDisabled(async (ctx) => {
      const d = ctx.firestore();
      await setDoc(doc(d, p('couples', C)), coupleDoc({ [A]: PA }));
      await setDoc(doc(d, cpath('partners', PA)), partner(PA, A, 'a'));
      await setDoc(doc(d, p('users', A)), { couple_id: C, partner_id: PA, created_at: serverTimestamp() });
      await setDoc(doc(d, p('invites', 'ABC234')), { couple_id: C, created_by: A, created_at: serverTimestamp() });
    });
  }

  function joinBatch(d, uid, partnerId, code) {
    const batch = writeBatch(d);
    batch.update(doc(d, p('couples', C)), {
      [`members.${uid}`]: partnerId,
      join_code: code,
      updated_at: serverTimestamp(),
    });
    batch.set(doc(d, cpath('partners', partnerId)), partner(partnerId, uid, 'b'));
    batch.set(doc(d, p('users', uid)), { couple_id: C, partner_id: partnerId, created_at: serverTimestamp() });
    batch.delete(doc(d, p('invites', code)));
    return batch;
  }

  test('B legge l\'invito e si unisce con il codice corretto', async () => {
    await seedInvite();
    const d = db(B);
    const invite = await assertSucceeds(getDoc(doc(d, p('invites', 'ABC234'))));
    if (invite.data().couple_id !== C) throw new Error('invito errato');
    // Prima dell'unione B non può leggere la coppia.
    await assertFails(getDoc(doc(d, p('couples', C))));
    await assertSucceeds(joinBatch(d, B, PB, 'ABC234').commit());
    await assertSucceeds(getDoc(doc(d, p('couples', C))));
  });

  test('codice sbagliato, ruolo A o spazio completo: unione negata', async () => {
    await seedInvite();
    const wrong = db(B);
    await assertFails(joinBatch(wrong, B, PB, 'ZZZ999').commit());
    const dB = db(B);
    const roleA = writeBatch(dB);
    roleA.update(doc(dB, p('couples', C)), {
      [`members.${B}`]: PB,
      join_code: 'ABC234',
      updated_at: serverTimestamp(),
    });
    roleA.set(doc(dB, cpath('partners', PB)), partner(PB, B, 'a'));
    await assertFails(roleA.commit());

    await assertSucceeds(joinBatch(db(B), B, PB, 'ABC234').commit());
    // Terzo account: lo spazio ha già due membri.
    await env.withSecurityRulesDisabled((ctx) =>
      setDoc(doc(ctx.firestore(), p('invites', 'NEW234')), { couple_id: C, created_by: A, created_at: serverTimestamp() }),
    );
    await env.withSecurityRulesDisabled((ctx) =>
      updateDoc(doc(ctx.firestore(), p('couples', C)), { invite_code: 'NEW234' }),
    );
    await assertFails(joinBatch(db(X), X, 'p-x', 'NEW234').commit());
  });

  test('inviti non elencabili, users leggibile solo dal titolare', async () => {
    await seedPairedCouple();
    await assertFails(getDocs(collection(db(B), 'invites')));
    await assertSucceeds(getDoc(doc(db(A), p('users', A))));
    await assertFails(getDoc(doc(db(A), p('users', B))));
  });

  test('i membri non possono modificare members né leggere coppie altrui', async () => {
    await seedPairedCouple();
    await assertFails(updateDoc(doc(db(B), p('couples', C)), { [`members.${A}`]: PB, updated_at: serverTimestamp() }));
    await assertSucceeds(updateDoc(doc(db(B), p('couples', C)), { split_mode: 'equal', updated_at: serverTimestamp() }));
    await assertFails(getDoc(doc(db(X), p('couples', C))));
  });

  test('ognuno modifica solo il proprio profilo', async () => {
    await seedPairedCouple();
    await assertSucceeds(setDoc(doc(db(B), cpath('partners', PB)), partner(PB, B, 'b'), { merge: true }));
    await assertFails(setDoc(doc(db(B), cpath('partners', PA)), partner(PA, B, 'a'), { merge: true }));
  });
});

// ============================================================ conti e privacy
describe('privacy dei conti', () => {
  beforeEach(seedPairedCouple);

  test('Privato invisibile, Solo saldo e Trasparente leggibili dal partner', async () => {
    const d = db(B);
    await assertFails(getDoc(doc(d, cpath('accounts', 'a-priv'))));
    const bal = await assertSucceeds(getDoc(doc(d, cpath('accounts', 'a-bal'))));
    if (bal.data().balance_cache_cents !== 99999) throw new Error('saldo attuale non leggibile');
    await assertSucceeds(getDoc(doc(d, cpath('accounts', 'a-tra'))));
    await assertSucceeds(getDoc(doc(d, cpath('accounts', 'joint'))));
  });

  test('le query del motore di sync sono consentite, l\'elenco completo no', async () => {
    const accounts = collection(db(B), cpath('accounts'));
    await assertSucceeds(getDocs(query(accounts, where('visibility', '==', 'transparent'))));
    await assertSucceeds(getDocs(query(accounts, where('visibility', '==', 'balance_only'))));
    await assertSucceeds(getDocs(query(accounts, where('owner_id', '==', PB))));
    await assertFails(getDocs(accounts));
    await assertFails(getDocs(query(accounts, where('owner_id', '==', PA))));
  });

  test('solo il proprietario modifica il conto e non può cederlo', async () => {
    await assertFails(setDoc(doc(db(B), cpath('accounts', 'a-tra')), account('a-tra', PA), { merge: true }));
    await assertSucceeds(setDoc(doc(db(A), cpath('accounts', 'a-tra')), account('a-tra', PA, { balance: 5 }), { merge: true }));
    await assertFails(setDoc(doc(db(A), cpath('accounts', 'a-tra')), account('a-tra', PB), { merge: true }));
    await assertFails(setDoc(doc(db(B), cpath('accounts', 'b-new')), account('b-new', PA)));
    await assertSucceeds(setDoc(doc(db(B), cpath('accounts', 'b-new')), account('b-new', PB)));
  });

  test('conto creato per errore: eliminazione logica solo da chi può modificarlo', async () => {
    // L'app elimina solo conti senza movimenti, impostando deleted_at
    // (i documenti non si cancellano mai davvero).
    const removed = (id, owner, opts) => ({
      ...account(id, owner, opts),
      deleted_at: '2026-12-03T10:00:00.000Z',
    });
    await assertFails(setDoc(doc(db(B), cpath('accounts', 'a-tra')), removed('a-tra', PA), { merge: true }));
    await assertSucceeds(setDoc(doc(db(A), cpath('accounts', 'a-tra')), removed('a-tra', PA), { merge: true }));
    await assertSucceeds(
      setDoc(doc(db(B), cpath('accounts', 'joint')), removed('joint', null, { joint: true }), { merge: true }),
    );
  });
});

describe('movimenti', () => {
  beforeEach(seedPairedCouple);

  const txs = (uid, accountId) => collection(db(uid), cpath('accounts', accountId, 'transactions'));

  test('Solo saldo e Privato: il partner non legge i movimenti', async () => {
    await assertSucceeds(getDocs(txs(B, 'a-tra')));
    await assertSucceeds(getDocs(txs(B, 'joint')));
    await assertFails(getDocs(txs(B, 'a-bal')));
    await assertFails(getDocs(txs(B, 'a-priv')));
    await assertFails(getDoc(doc(db(B), cpath('accounts', 'a-bal', 'transactions', 't-bal'))));
    await assertSucceeds(getDocs(txs(A, 'a-priv')));
  });

  test('le spese di coppia da un conto privato restano visibili in shared_transactions', async () => {
    const shared = await assertSucceeds(getDocs(collection(db(B), cpath('shared_transactions'))));
    if (shared.size !== 1) throw new Error('copia condivisa mancante');
    await assertFails(getDocs(collection(db(X), cpath('shared_transactions'))));
  });

  test('scritture consentite solo su conti propri/cointestati o a proprio nome', async () => {
    await assertFails(setDoc(doc(db(B), cpath('accounts', 'a-bal', 'transactions', 'x1')), tx('x1', 'a-bal', PA, PB)));
    await assertSucceeds(setDoc(doc(db(B), cpath('accounts', 'joint', 'transactions', 'x2')), tx('x2', 'joint', PB, PB)));
    await assertFails(setDoc(doc(db(B), cpath('accounts', 'joint', 'transactions', 'x3')), tx('x3', 'a-bal', PB, PB)));
    // updated_by deve essere chi scrive, updated_at l'ora del server.
    await assertFails(setDoc(doc(db(B), cpath('accounts', 'joint', 'transactions', 'x4')), tx('x4', 'joint', PB, PA)));
    await assertFails(
      setDoc(doc(db(B), cpath('accounts', 'joint', 'transactions', 'x5')), {
        ...tx('x5', 'joint', PB, PB),
        updated_at: Timestamp.fromDate(new Date('2020-01-01')),
      }),
    );
  });

  test('vincoli sugli importi e sulle quote di coppia', async () => {
    const path = (id) => doc(db(A), cpath('accounts', 'a-tra', 'transactions', id));
    await assertFails(setDoc(path('v1'), tx('v1', 'a-tra', PA, PA, { amount_cents: 0 })));
    await assertFails(setDoc(path('v2'), tx('v2', 'a-tra', PA, PA, { amount_cents: 12.5 })));
    await assertFails(setDoc(path('v3'), tx('v3', 'a-tra', PA, PA, { is_shared: true, share_a_cents: 100, share_b_cents: 100 })));
    await assertFails(setDoc(path('v4'), tx('v4', 'a-tra', PA, PA, { kind: 'transfer', to_account_id: 'a-tra' })));
    await assertSucceeds(setDoc(path('v5'), tx('v5', 'a-tra', PA, PA, { kind: 'adjustment', amount_cents: -500 })));
  });

  test('cambio di conto: lapide nel vecchio percorso, solo per chi può modificare', async () => {
    const d = db(A);
    const batch = writeBatch(d);
    batch.set(doc(d, cpath('accounts', 'a-tra', 'transactions', 't-tra')), {
      id: 't-tra',
      couple_id: C,
      account_id: 'a-tra',
      partner_id: PA,
      updated_by: PA,
      updated_at: serverTimestamp(),
      tombstone: true,
    });
    batch.set(doc(d, cpath('accounts', 'a-bal', 'transactions', 't-tra')), tx('t-tra', 'a-bal', PA, PA));
    await assertSucceeds(batch.commit());

    await assertFails(
      setDoc(doc(db(B), cpath('accounts', 'a-bal', 'transactions', 't-tra')), {
        id: 't-tra',
        couple_id: C,
        account_id: 'a-bal',
        partner_id: PB,
        updated_by: PB,
        updated_at: serverTimestamp(),
        tombstone: true,
      }),
    );
  });

  test('copia condivisa: il partner non la altera, il proprietario la revoca', async () => {
    const tampered = tx('t-shared', 'b-own', PB, PB, { is_shared: true, share_a_cents: 625, share_b_cents: 625 });
    await assertFails(setDoc(doc(db(B), cpath('shared_transactions', 't-shared')), tampered));
    const revocation = {
      id: 't-shared',
      couple_id: C,
      partner_id: PA,
      updated_by: PA,
      updated_at: serverTimestamp(),
      revoked: true,
    };
    await assertSucceeds(setDoc(doc(db(A), cpath('shared_transactions', 't-shared')), revocation));
    const after = await getDoc(doc(db(B), cpath('shared_transactions', 't-shared')));
    if ('amount_cents' in after.data()) throw new Error('la revoca contiene ancora dati');
    await assertFails(
      setDoc(doc(db(B), cpath('shared_transactions', 't-shared')), { ...revocation, partner_id: PB, updated_by: PB }),
    );
  });

  test('i documenti non si cancellano', async () => {
    const { deleteDoc } = await import('firebase/firestore');
    await assertFails(deleteDoc(doc(db(A), cpath('accounts', 'a-tra', 'transactions', 't-tra'))));
    await assertFails(deleteDoc(doc(db(A), cpath('accounts', 'a-tra'))));
  });
});

// ======================================================== altre collezioni
describe('obiettivi, ricorrenze, scontrini, wishlist, entrate', () => {
  beforeEach(seedPairedCouple);

  test('obiettivi privati del partner nascosti', async () => {
    const goals = collection(db(B), cpath('goals'));
    await assertSucceeds(getDocs(query(goals, where('owner_id', '==', PB))));
    await assertSucceeds(getDocs(query(goals, where('owner_id', '==', null))));
    await assertSucceeds(getDocs(query(goals, where('is_private', '==', false))));
    await assertFails(getDocs(goals));
    await assertFails(getDoc(doc(db(B), cpath('goals', 'g-a-priv'))));
    await assertFails(setDoc(doc(db(B), cpath('goals', 'g-a-pub')), goal('g-a-pub', PA, false), { merge: true }));
    await assertSucceeds(setDoc(doc(db(B), cpath('goals', 'g-couple')), goal('g-couple', null, false), { merge: true }));
  });

  test('ricorrenze: visibili per conto trasparente, condivise o di coppia', async () => {
    const rules = collection(db(B), cpath('recurring_rules'));
    await assertSucceeds(getDocs(query(rules, where('account_id', '==', 'a-tra'))));
    await assertFails(getDocs(query(rules, where('account_id', '==', 'a-bal'))));
    await assertSucceeds(getDocs(query(rules, where('is_shared', '==', true))));
    await assertSucceeds(getDocs(query(rules, where('owner_id', '==', null))));
    await assertFails(getDoc(doc(db(B), cpath('recurring_rules', 'r-bal'))));
  });

  test('ricorrenze e programmate: passaggio owner_id tra personale e coppia consentito solo al titolare/membro', async () => {
    // Anna sposta la propria ricorrenza su conto cointestato (PA → null) e la riporta personale (null → PA).
    await assertSucceeds(
      setDoc(doc(db(A), cpath('recurring_rules', 'r-tra')), recurring('r-tra', null, 'joint', true), { merge: true }),
    );
    await assertSucceeds(
      setDoc(doc(db(A), cpath('recurring_rules', 'r-joint')), recurring('r-joint', PA, 'a-tra', false), { merge: true }),
    );
    // Anna non può intestare una ricorrenza a Luca (PA → PB o null → PB).
    await assertFails(
      setDoc(doc(db(A), cpath('recurring_rules', 'r-bal')), recurring('r-bal', PB, 'b-own', false), { merge: true }),
    );
    // Luca non può toccare una ricorrenza personale di Anna né spostarla a coppia o a sé.
    await assertFails(
      setDoc(doc(db(B), cpath('recurring_rules', 'r-bal')), recurring('r-bal', null, 'joint', true), { merge: true }),
    );
    await assertFails(
      setDoc(doc(db(B), cpath('recurring_rules', 'r-bal')), recurring('r-bal', PB, 'b-own', false), { merge: true }),
    );

    // Spese programmate: Anna sposta la propria tra personale (PA) e condivisa (null) e viceversa.
    await assertSucceeds(
      setDoc(doc(db(A), cpath('scheduled_expenses', 's-a')), scheduled('s-a', null, 'joint', true), { merge: true }),
    );
    await assertSucceeds(
      setDoc(doc(db(A), cpath('scheduled_expenses', 's-couple')), scheduled('s-couple', PA, 'a-tra', false), { merge: true }),
    );
    // Luca può rendere personale una programmata condivisa (null → PB), ma non toccare quella di Anna o intestare ad Anna.
    await assertSucceeds(
      setDoc(doc(db(B), cpath('scheduled_expenses', 's-a')), scheduled('s-a', PB, 'b-own', false), { merge: true }),
    );
    await assertFails(
      setDoc(doc(db(A), cpath('scheduled_expenses', 's-a')), scheduled('s-a', PA, 'a-tra', false), { merge: true }),
    );
    await assertFails(
      setDoc(doc(db(B), cpath('scheduled_expenses', 's-couple')), scheduled('s-couple', null, 'joint', true), { merge: true }),
    );
    await assertFails(
      setDoc(doc(db(A), cpath('scheduled_expenses', 's-couple')), scheduled('s-couple', PB, 'b-own', false), { merge: true }),
    );
    // Estraneo sempre negato.
    await assertFails(
      setDoc(doc(db(X), cpath('recurring_rules', 'r-tra')), recurring('r-tra', null, 'joint', true), { merge: true }),
    );
    await assertFails(
      setDoc(doc(db(X), cpath('scheduled_expenses', 's-couple')), scheduled('s-couple', null, 'joint', true), { merge: true }),
    );
  });

  test('scontrini: del proprietario o resi visibili al partner', async () => {
    const receipts = collection(db(B), cpath('receipts'));
    await assertSucceeds(getDocs(query(receipts, where('owner_id', '==', PB))));
    await assertSucceeds(getDocs(query(receipts, where('partner_visible', '==', true))));
    await assertFails(getDocs(receipts));
    await assertFails(getDoc(doc(db(B), cpath('receipts', 'rc-priv'))));
    await assertFails(setDoc(doc(db(B), cpath('receipts', 'rc-vis')), receipt('rc-vis', PA, true), { merge: true }));
    await assertFails(setDoc(doc(db(A), cpath('receipts', 'rc-x')), { ...receipt('rc-x', PA, false), local_path: '/data/x.jpg' }));
  });

  test('idee regalo nascoste al destinatario', async () => {
    const items = collection(db(B), cpath('wishlist_items'));
    await assertFails(getDoc(doc(db(B), cpath('wishlist_items', 'w-gift'))));
    await assertSucceeds(getDocs(query(items, where('for_partner_id', '==', null))));
    await assertSucceeds(getDocs(query(items, where('for_partner_id', '==', PA))));
    await assertSucceeds(getDocs(query(collection(db(A), cpath('wishlist_items')), where('added_by', '==', PA))));
    await assertSucceeds(getDoc(doc(db(A), cpath('wishlist_items', 'w-gift'))));
    await assertSucceeds(setDoc(doc(db(B), cpath('wishlist_items', 'w-open')), { ...wish('w-open', PA, null), is_done: true }, { merge: true }));
  });

  test('entrate condivise in lettura, modificabili solo dal titolare', async () => {
    await assertSucceeds(getDocs(collection(db(B), cpath('incomes'))));
    await assertFails(setDoc(doc(db(B), cpath('incomes', 'i-a')), income('i-a', PA), { merge: true }));
    await assertSucceeds(setDoc(doc(db(B), cpath('incomes', 'i-b')), income('i-b', PB)));
    await assertFails(getDocs(collection(db(X), cpath('incomes'))));
  });

  test('cursore incrementale su updated_at consentito', async () => {
    const since = Timestamp.fromDate(new Date('2020-01-01'));
    await assertSucceeds(getDocs(query(collection(db(B), cpath('partners')), where('updated_at', '>', since))));
    await assertSucceeds(getDocs(query(collection(db(B), cpath('accounts', 'a-tra', 'transactions')), where('updated_at', '>', since))));
    await assertFails(getDocs(query(collection(db(B), cpath('accounts', 'a-bal', 'transactions')), where('updated_at', '>', since))));
  });
});

describe('Conto Titoli: posizioni e compravendite', () => {
  beforeEach(seedPairedCouple);

  const holdings = (uid, accountId) => collection(db(uid), cpath('accounts', accountId, 'holdings'));

  test('le posizioni seguono la privacy del conto padre', async () => {
    await assertSucceeds(getDocs(holdings(B, 'a-tra')));
    await assertSucceeds(getDocs(holdings(B, 'joint')));
    await assertFails(getDocs(holdings(B, 'a-bal')));
    await assertFails(getDocs(holdings(B, 'a-priv')));
    await assertFails(getDoc(doc(db(B), cpath('accounts', 'a-bal', 'holdings', 'h-bal'))));
    await assertSucceeds(getDocs(holdings(A, 'a-priv')));
    await assertSucceeds(getDocs(holdings(A, 'a-bal')));
    await assertFails(getDocs(holdings(X, 'a-tra')));
    // Con "Solo saldo" il partner vede il totale (titoli inclusi) sul conto.
    const bal = await assertSucceeds(getDoc(doc(db(B), cpath('accounts', 'a-bal'))));
    if (bal.data().balance_cache_cents !== 99999) throw new Error('totale non leggibile');
  });

  test('solo chi gestisce il conto modifica le posizioni', async () => {
    const path = (uid, accountId, id) => doc(db(uid), cpath('accounts', accountId, 'holdings', id));
    await assertSucceeds(setDoc(path(A, 'a-bal', 'n1'), holding('n1', 'a-bal')));
    await assertSucceeds(setDoc(path(A, 'a-tra', 'h-tra'), holding('h-tra', 'a-tra', { quantity: 13 }), { merge: true }));
    await assertFails(setDoc(path(B, 'a-tra', 'h-tra'), holding('h-tra', 'a-tra', { quantity: 1 }), { merge: true }));
    await assertFails(setDoc(path(B, 'a-tra', 'n2'), holding('n2', 'a-tra')));
    await assertSucceeds(setDoc(path(B, 'joint', 'n3'), holding('n3', 'joint')));
    await assertFails(setDoc(path(A, 'a-tra', 'n4'), holding('n4', 'a-bal')));
  });

  test('vincoli sui dati delle posizioni', async () => {
    const path = (id) => doc(db(A), cpath('accounts', 'a-tra', 'holdings', id));
    await assertFails(setDoc(path('v1'), holding('v1', 'a-tra', { quantity: -1 })));
    await assertFails(setDoc(path('v2'), holding('v2', 'a-tra', { asset_type: 'derivative' })));
    await assertFails(setDoc(path('v3'), holding('v3', 'a-tra', { currency: 'euro' })));
    await assertFails(setDoc(path('v4'), holding('v4', 'a-tra', { name: '' })));
    await assertFails(setDoc(path('v5'), holding('v5', 'a-tra', { avg_cost: -3 })));
    await assertSucceeds(setDoc(path('v6'), holding('v6', 'a-tra', { symbol: '', asset_type: 'bond', quantity: 10000, avg_cost: 97.8, manual_price: 98.45 })));
    await assertSucceeds(setDoc(path('v7'), holding('v7', 'a-tra', { quantity: 0, avg_cost: null, deleted_at: T })));
  });

  test('compravendite: rettifiche di liquidità collegate a una posizione', async () => {
    const path = (id) => doc(db(A), cpath('accounts', 'a-tra', 'transactions', id));
    const trade = (id, extra) => tx(id, 'a-tra', PA, PA, {
      kind: 'adjustment',
      amount_cents: -21670,
      category: null,
      holding_id: 'h-tra',
      quantity: 1.75,
      ...extra,
    });
    await assertSucceeds(setDoc(path('k1'), trade('k1')));
    await assertSucceeds(setDoc(path('k2'), trade('k2', { amount_cents: 30500, quantity: -1.8 })));
    await assertFails(setDoc(path('k3'), trade('k3', { kind: 'expense', amount_cents: 21670 })));
    await assertFails(setDoc(path('k4'), trade('k4', { quantity: null })));
    await assertFails(setDoc(path('k5'), trade('k5', { quantity: '1,75' })));
    // I movimenti delle versioni precedenti (senza i nuovi campi) restano validi.
    await assertSucceeds(setDoc(path('k6'), tx('k6', 'a-tra', PA, PA)));
  });
});

describe('stipendi confermati', () => {
  beforeEach(seedPairedCouple);

  test('visibili a entrambi, confermati solo dal titolare', async () => {
    await assertSucceeds(getDocs(collection(db(B), cpath('income_confirmations'))));
    await assertSucceeds(getDoc(doc(db(A), cpath('income_confirmations', 'c-a'))));
    await assertFails(getDocs(collection(db(X), cpath('income_confirmations'))));
    await assertFails(setDoc(doc(db(B), cpath('income_confirmations', 'c-a')), confirmation('c-a', PA, { amount_cents: 1 }), { merge: true }));
    await assertFails(setDoc(doc(db(B), cpath('income_confirmations', 'c-x')), confirmation('c-x', PA)));
    await assertSucceeds(setDoc(doc(db(B), cpath('income_confirmations', 'c-b')), confirmation('c-b', PB, { account_id: 'b-own' })));
    await assertSucceeds(setDoc(doc(db(A), cpath('income_confirmations', 'c-a')), confirmation('c-a', PA, { amount_cents: 240000 }), { merge: true }));
  });

  test('vincoli: importi interi non negativi, conto se lo stipendio è arrivato', async () => {
    const path = (id) => doc(db(A), cpath('income_confirmations', id));
    await assertFails(setDoc(path('v1'), confirmation('v1', PA, { amount_cents: -5 })));
    await assertFails(setDoc(path('v2'), confirmation('v2', PA, { amount_cents: 2150.5 })));
    await assertFails(setDoc(path('v3'), confirmation('v3', PA, { account_id: null })));
    await assertFails(setDoc(path('v4'), confirmation('v4', PA, { month: '2026-11' })));
    await assertSucceeds(setDoc(path('v5'), confirmation('v5', PA, { amount_cents: 0, account_id: null, transaction_id: null })));
  });
});

describe('soglie mensili di categoria (category_budgets)', () => {
  beforeEach(seedPairedCouple);

  test('privacy: coppia e pubbliche leggibili, private invisibili al partner', async () => {
    const budgets = collection(db(B), cpath('category_budgets'));
    await assertSucceeds(getDocs(query(budgets, where('owner_id', '==', null))));
    await assertSucceeds(getDocs(query(budgets, where('owner_id', '==', PB))));
    await assertSucceeds(getDocs(query(budgets, where('is_private', '==', false))));
    await assertFails(getDocs(budgets));
    await assertFails(getDoc(doc(db(B), cpath('category_budgets', 'cb-a-priv'))));
    await assertSucceeds(getDoc(doc(db(A), cpath('category_budgets', 'cb-a-priv'))));
    await assertFails(getDoc(doc(db(X), cpath('category_budgets', 'cb-couple'))));
  });

  test('scritture: coppia da entrambi, personali solo dal titolare, vincoli rispettati', async () => {
    await assertSucceeds(
      setDoc(doc(db(B), cpath('category_budgets', 'cb-couple')), categoryBudget('cb-couple', null, { limit: 60000 }), { merge: true }),
    );
    await assertFails(
      setDoc(doc(db(B), cpath('category_budgets', 'cb-a-pub')), categoryBudget('cb-a-pub', PA, { limit: 10000 }), { merge: true }),
    );
    await assertSucceeds(
      setDoc(doc(db(B), cpath('category_budgets', 'cb-b-priv')), categoryBudget('cb-b-priv', PB, { category: 'svago', limit: 12000, isPrivate: true })),
    );
    // Limite <= 0 o soglia di coppia marcata privata: negato.
    await assertFails(
      setDoc(doc(db(A), cpath('category_budgets', 'cb-zero')), categoryBudget('cb-zero', null, { limit: 0 })),
    );
    await assertFails(
      setDoc(doc(db(A), cpath('category_budgets', 'cb-bad-priv')), { ...categoryBudget('cb-bad-priv', null), is_private: true }),
    );
    // Non si può trasferire la proprietà di una soglia esistente.
    await assertFails(
      setDoc(doc(db(A), cpath('category_budgets', 'cb-a-pub')), categoryBudget('cb-a-pub', PB), { merge: true }),
    );
  });
});

// ================================================================= storage
describe('storage: foto degli scontrini', () => {
  beforeEach(seedPairedCouple);

  const photo = (uid, receiptId, name = 'photo.jpg') =>
    ref(env.authenticatedContext(uid).storage(), cpath('receipts', receiptId, name));
  const jpeg = new Uint8Array([0xff, 0xd8, 0xff, 0xe0, 1, 2, 3, 4]);
  const meta = (uid) => ({ contentType: 'image/jpeg', customMetadata: { owner_uid: uid } });

  test('caricamento del proprietario e limiti', async () => {
    await assertSucceeds(uploadBytes(photo(A, 'rc-priv'), jpeg, meta(A)));
    await assertFails(uploadBytes(photo(B, 'rc-priv'), jpeg, meta(B)));
    await assertFails(uploadBytes(photo(X, 'rc-x'), jpeg, meta(X)));
    await assertFails(uploadBytes(photo(A, 'rc-a2'), jpeg, meta(B)));
    await assertFails(uploadBytes(photo(A, 'rc-a3', 'altro.jpg'), jpeg, meta(A)));
    await assertFails(uploadBytes(photo(A, 'rc-a4'), jpeg, { contentType: 'application/pdf', customMetadata: { owner_uid: A } }));
    await assertFails(uploadBytes(photo(A, 'rc-a5'), new Uint8Array(5 * 1024 * 1024 + 1), meta(A)));
  });

  test('lettura: proprietario sempre, partner solo se lo scontrino è visibile', async () => {
    await assertSucceeds(uploadBytes(photo(A, 'rc-priv'), jpeg, meta(A)));
    await assertSucceeds(uploadBytes(photo(A, 'rc-vis'), jpeg, meta(A)));
    await assertSucceeds(getBytes(photo(A, 'rc-priv')));
    await assertFails(getBytes(photo(B, 'rc-priv')));
    await assertSucceeds(getBytes(photo(B, 'rc-vis')));
    await assertFails(getBytes(photo(X, 'rc-vis')));
  });
});
