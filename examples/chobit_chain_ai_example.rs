//------------------//
// Action Evaluator //
//------------------//
// Inputs action and outputs evaluation value.

extern crate chobitlibs;

use chobitlibs::chobit_ai::{
    MathVec,
    Activation,
    ChobitChainAi,
    ChobitMlChainAi,
    MlChainAiCache
};

use chobitlibs::chobit_rand::ChobitRand;

//---------//
// Actions //
//---------//
#[derive(Debug, Clone, Copy, PartialEq)]
enum Action {
    Punch,
    Kick,
    Throw
}

//--------------------------//
// Best sequence of actions //
//--------------------------//
static BEST_ACTIONS: [Action; 5] = [
    Action::Kick,
    Action::Punch,
    Action::Punch,
    Action::Kick,
    Action::Throw
];

// Action to features
fn action_to_features(action: Action, features: &mut MathVec<IN>) {
    match action {
        Action::Punch => {
            features[0] = 1.0;
            features[1] = -1.0;
            features[2] = -1.0;
        },

        Action::Kick => {
            features[0] = -1.0;
            features[1] = 1.0;
            features[2] = -1.0;
        },

        Action::Throw => {
            features[0] = -1.0;
            features[1] = -1.0;
            features[2] = 1.0;
        },
    }
}

const IN: usize = 3;  // num actions.
const MIDDLE: usize = 32;
const OUT: usize = 1;  // one evaluation value.

//-----------------//
// Machine Leaning //
//-----------------//
fn machine_leaning(
    mut ai: ChobitChainAi<OUT, MIDDLE, IN>
) -> ChobitChainAi<OUT, MIDDLE, IN>{
    let mut rng = ChobitRand::new("example_chobit_chain_ai".as_bytes());

    // (((1))) Initialize AI --------------------

    ai.for_each_weight_mut(|val| {
        *val = ((rng.next_f64() * 2.0) - 1.0) as f32;
    });

    // (((2))) Ready for machine learning --------------------

    // Wraps AI for machine learning.
    let mut ai = ChobitMlChainAi::<OUT, MIDDLE, IN>::new(ai);

    // Caches for Action::Punch.
    let mut punch_caches: [MlChainAiCache<OUT, MIDDLE, IN>; 5] = [
        MlChainAiCache::<OUT, MIDDLE, IN>::new(),
        MlChainAiCache::<OUT, MIDDLE, IN>::new(),
        MlChainAiCache::<OUT, MIDDLE, IN>::new(),
        MlChainAiCache::<OUT, MIDDLE, IN>::new(),
        MlChainAiCache::<OUT, MIDDLE, IN>::new()
    ];

    // Caches for Action::Kick.
    let mut kick_caches: [MlChainAiCache<OUT, MIDDLE, IN>; 5] = [
        MlChainAiCache::<OUT, MIDDLE, IN>::new(),
        MlChainAiCache::<OUT, MIDDLE, IN>::new(),
        MlChainAiCache::<OUT, MIDDLE, IN>::new(),
        MlChainAiCache::<OUT, MIDDLE, IN>::new(),
        MlChainAiCache::<OUT, MIDDLE, IN>::new()
    ];

    // Caches for Action::Throw.
    let mut throw_caches: [MlChainAiCache<OUT, MIDDLE, IN>; 5] = [
        MlChainAiCache::<OUT, MIDDLE, IN>::new(),
        MlChainAiCache::<OUT, MIDDLE, IN>::new(),
        MlChainAiCache::<OUT, MIDDLE, IN>::new(),
        MlChainAiCache::<OUT, MIDDLE, IN>::new(),
        MlChainAiCache::<OUT, MIDDLE, IN>::new()
    ];

    // Variables.
    let mut input_error = MathVec::<IN>::new();
    let mut output_error = MathVec::<OUT>::new();
    let mut state_error = MathVec::<MIDDLE>::new();
    let mut prev_state_error_punch = MathVec::<MIDDLE>::new();
    let mut prev_state_error_kick = MathVec::<MIDDLE>::new();
    let mut prev_state_error_throw = MathVec::<MIDDLE>::new();

    let mut train_in = MathVec::<IN>::new();
    let mut train_out = MathVec::<OUT>::new();
    let mut state = MathVec::<MIDDLE>::new();

    // (((3))) Starts machine learning --------------------

    const EPOCH: usize = 50;
    const BATCH_SIZE: usize = 10;
    const RATE: f32 = 0.01;

    for _ in 0..EPOCH {
        for _ in 0..BATCH_SIZE {
            //-------//
            // Ready //
            //-------//

            state.clear();

            punch_caches.iter_mut().zip(
                kick_caches.iter_mut()
            ).zip(
                throw_caches.iter_mut()
            ).for_each(|((punch_cache, kick_cache), throw_cache)| {

                // Evaluates Action::Punch and writes cache. ----------

                action_to_features(Action::Punch, &mut train_in);

                ai.ready(&train_in, &state, punch_cache);

                let punch_score = punch_cache.output()[0];

                // Evaluates Action::Kick and writes cache. ----------

                action_to_features(Action::Kick, &mut train_in);

                ai.ready(&train_in, &state, kick_cache);

                let kick_score = kick_cache.output()[0];

                // Evaluates Action::Throw and writes cache. ----------

                action_to_features(Action::Throw, &mut train_in);

                ai.ready(&train_in, &state, throw_cache);

                let throw_score = throw_cache.output()[0];

                // Next state is best action's. ----------

                if (punch_score > kick_score)
                    && (punch_score > throw_score)
                {
                    state.copy_from(punch_cache.next_state());
                } else if (kick_score > punch_score)
                    && (kick_score > throw_score)
                {
                    state.copy_from(kick_cache.next_state());
                } else {
                    state.copy_from(throw_cache.next_state());
                }
            });

            //-------//
            // Study //
            //-------//

            // Studies from the LAST action to the FIRST action.
            state_error.clear();
            prev_state_error_punch.clear();
            prev_state_error_kick.clear();
            prev_state_error_throw.clear();

            BEST_ACTIONS.iter().zip(
                punch_caches.iter()
            ).zip(
                kick_caches.iter()
            ).zip(
                throw_caches.iter()
            ).rev().for_each(
                |(((best_action, punch_cache), kick_cache), throw_cache)| {
                    // (1) Updates state_error. ---------
                    if (punch_cache.output()[0] > kick_cache.output()[0])
                        && (punch_cache.output()[0] > throw_cache.output()[0])
                    {
                        state_error.copy_from(&prev_state_error_punch);
                    }
                    else  if (kick_cache.output()[0] > punch_cache.output()[0])
                        && (kick_cache.output()[0] > throw_cache.output()[0])
                    {
                        state_error.copy_from(&prev_state_error_kick);
                    } else {
                        state_error.copy_from(&prev_state_error_throw);
                    }

                    // (2) Calculates output error and studies gradients.

                    // Studies evaluation value of Action::Punch. ----------

                    train_out[0] = if *best_action == Action::Punch {
                        1.0f32
                    } else {
                        -1.0f32
                    };

                    punch_cache.calc_output_error(
                        &train_out,
                        &mut output_error
                    );

                    ai.study(
                        &output_error,
                        &state_error,
                        punch_cache,
                        &mut input_error,
                        &mut prev_state_error_punch
                    );

                    // Studies evaluation value of Action::Kick. ----------

                    train_out[0] = if *best_action == Action::Kick {
                        1.0f32
                    } else {
                        -1.0f32
                    };

                    kick_cache.calc_output_error(
                        &train_out,
                        &mut output_error
                    );

                    ai.study(
                        &output_error,
                        &state_error,
                        kick_cache,
                        &mut input_error,
                        &mut prev_state_error_kick
                    );

                    // Studies evaluation value of Action::Throw. ----------

                    train_out[0] = if *best_action == Action::Throw {
                        1.0f32
                    } else {
                        -1.0f32
                    };

                    throw_cache.calc_output_error(
                        &train_out,
                        &mut output_error
                    );

                    ai.study(
                        &output_error,
                        &state_error,
                        throw_cache,
                        &mut input_error,
                        &mut prev_state_error_throw
                    );
                }
            );
        }

        ai.update(RATE);  // Applies gradients.
    }

    // Unwraps.
    ai.drop()
}

//---------//
// Test AI //
//---------//
fn test_ai(ai: ChobitChainAi<OUT, MIDDLE, IN>) {
    // Variables.
    let mut input = MathVec::<IN>::new();
    let mut output = MathVec::<OUT>::new();
    let mut state = MathVec::<MIDDLE>::new();

    let mut next_state_punch = MathVec::<MIDDLE>::new();
    let mut next_state_kick = MathVec::<MIDDLE>::new();
    let mut next_state_throw = MathVec::<MIDDLE>::new();

    let mut tmpbuf_1 = MathVec::<MIDDLE>::new();
    let mut tmpbuf_2 = MathVec::<MIDDLE>::new();

    // Tests AI. --------------------

    BEST_ACTIONS.iter().for_each(|best_action| {

        // Calculates evaluation value of Action::Punch. ----------

        let punch_score = {
            action_to_features(Action::Punch, &mut input);

            ai.calc(
                &input,
                &state,
                &mut output,
                &mut next_state_punch,
                &mut tmpbuf_1,
                &mut tmpbuf_2
            );

            output[0]
        };

        // Calculates evaluation value of Action::Kick. ----------

        let kick_score = {
            action_to_features(Action::Kick, &mut input);

            ai.calc(
                &input,
                &state,
                &mut output,
                &mut next_state_kick,
                &mut tmpbuf_1,
                &mut tmpbuf_2
            );

            output[0]
        };

        // Calculates evaluation value of Action::Throw. ----------

        let throw_score = {
            action_to_features(Action::Throw, &mut input);

            ai.calc(
                &input,
                &state,
                &mut output,
                &mut next_state_throw,
                &mut tmpbuf_1,
                &mut tmpbuf_2
            );

            output[0]
        };

        // Checks and choices the best action. ----------
        match *best_action {
            Action::Punch => {
                assert!(
                    (punch_score > kick_score) && (punch_score > throw_score)
                );

                println!("Best Action is Punch!");

                state.copy_from(&next_state_punch);
            },

            Action::Kick => {
                assert!(
                    (kick_score > punch_score) && (kick_score > throw_score)
                );

                println!("Best Action is Kick!");

                state.copy_from(&next_state_kick);
            },

            Action::Throw => {
                assert!(
                    (throw_score > punch_score) && (throw_score > kick_score)
                );

                println!("Best Action is Throw!");

                state.copy_from(&next_state_throw);
            },
        }
    });
}

fn main() {
    let ai = ChobitChainAi::<OUT, MIDDLE, IN>::new(Activation::SoftSign);

    let ai = machine_leaning(ai);

    test_ai(ai);
}
