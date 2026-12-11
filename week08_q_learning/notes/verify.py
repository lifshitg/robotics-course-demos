"""Verify the worked mathematics, PDF structure/layout, figure and legacy preservation.

Requires PyMuPDF. Use --render to write ignored per-page previews. No demo runs.
"""
from __future__ import annotations

import argparse
from fractions import Fraction as F
import hashlib
import json
from pathlib import Path
import re
import statistics
import unicodedata

import pymupdf

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
PDF = HERE.parent / "MODEL_FREE_PREDICTION_AND_CONTROL_NOTES.pdf"


def check_math():
    gamma, alpha, lam = F(9, 10), F(1, 5), F(1, 2)
    rewards = [F(1), F(2), F(3)]
    states = ["S", "U", "S", "terminal"]
    values = {"S": F(2), "U": F(4), "terminal": F(0)}

    def n_return(t, n, rewards, states, values, gamma):
        end = min(t + n, len(rewards))
        result = sum(gamma**(k-t) * rewards[k] for k in range(t, end))
        if end < len(rewards):
            result += gamma**(end-t) * values[states[end]]
        return result

    def lambda_return(t, rewards, states, values, gamma, lam):
        remaining = len(rewards) - t
        weights = [(1-lam)*lam**(n-1) for n in range(1, remaining)] + [lam**(remaining-1)]
        assert sum(weights) == 1
        return sum(w*n_return(t, n, rewards, states, values, gamma)
                   for n, w in enumerate(weights, 1))

    returns = [n_return(t, 99, rewards, states, values, gamma) for t in range(3)]
    assert returns == [F(523, 100), F(47, 10), F(3)]
    assert (returns[0]+returns[2])/2 == F(823, 200)
    assert F(2) + alpha*(returns[0]-2) == F(1323, 500)
    horizons = [n_return(0, n, rewards, states, values, gamma) for n in (1, 2, 3)]
    assert horizons == [F(46, 10), F(442, 100), F(523, 100)]
    assert sum(horizons[:2])/2 == F(451, 100)
    target = lambda_return(0, rewards, states, values, gamma, lam)
    assert target == F(47125, 10000)
    td_errors = [rewards[t]+gamma*values[states[t+1]]-values[states[t]] for t in range(3)]
    assert td_errors == [F(26, 10), F(-2, 10), F(1)]
    trace, traces, delta_s = F(0), [], F(0)
    for t, delta in enumerate(td_errors):
        trace = gamma*lam*trace + (states[t] == "S")
        traces.append(trace)
        delta_s += alpha*delta*trace
    assert traces == [F(1), F(45, 100), F(12025, 10000)]
    assert delta_s == F(7425, 10000)
    forward_s = alpha*sum(lambda_return(t, rewards, states, values, gamma, lam)-values["S"]
                          for t in (0, 2))
    assert forward_s == delta_s

    # Validate the telescoping identities beyond the printed trajectory, including
    # repeated states, one-transition episodes and all endpoint weights.
    identity_cases = 0
    for length in (1, 2, 3, 7):
        for g in (F(0), F(9, 10), F(1)):
            for l in (F(0), F(1, 2), F(1)):
                rs = [F((k*3) % 7 - 2) for k in range(length)]
                ss = ["S" if k % 2 == 0 else "U" for k in range(length)] + ["terminal"]
                deltas = [rs[t]+g*values[ss[t+1]]-values[ss[t]] for t in range(length)]
                backward = {"S": F(0), "U": F(0)}
                eligibility = {"S": F(0), "U": F(0)}
                forward = {"S": F(0), "U": F(0)}
                for t, delta in enumerate(deltas):
                    for state in backward:
                        eligibility[state] = g*l*eligibility[state] + (ss[t] == state)
                        backward[state] += delta*eligibility[state]
                    forward[ss[t]] += lambda_return(t, rs, ss, values, g, l)-values[ss[t]]
                    weighted_errors = sum((g*l)**(k-t)*deltas[k] for k in range(t, length))
                    assert weighted_errors == lambda_return(t, rs, ss, values, g, l)-values[ss[t]]
                assert backward == forward
                identity_cases += 1

    # Conditional importance sampling update: the lecture's target-weighted form
    # and rho*TD-error have equal expectation but not equal individual samples.
    p, behavior, sample_targets = [F(4, 5), F(1, 5)], [F(1, 2)]*2, [F(1), F(3)]
    weights = [pi/b for pi, b in zip(p, behavior)]
    assert weights == [F(8, 5), F(2, 5)]
    direct = sum(pi*x for pi, x in zip(p, sample_targets))
    weighted = sum(b*w*x for b, w, x in zip(behavior, weights, sample_targets))
    assert direct == weighted == F(7, 5)
    target_form = sum(b*(w*x-2) for b, w, x in zip(behavior, weights, sample_targets))
    error_form = sum(b*w*(x-2) for b, w, x in zip(behavior, weights, sample_targets))
    assert target_form == error_form
    assert weights[0]*sample_targets[0]-2 != weights[0]*(sample_targets[0]-2)

    # The new Q-learning explanation holds for unique and tied maxima: enumerate
    # the epsilon-greedy behavior distribution and its greedy target correction.
    greedy_correction_cases = 0
    for q_values in ([F(4), F(1), F(-2), F(0)],
                     [F(4), F(4), F(-2), F(0)], [F(0)]*4):
        best_value = max(q_values)
        maximizers = sum(q == best_value for q in q_values)
        greedy = [F(1, maximizers) if q == best_value else F(0) for q in q_values]
        for exploration in (F(1, 5), F(1)):
            behavior_q = [(1-exploration)*pi + exploration/len(q_values) for pi in greedy]
            corrected = sum(b*(pi/b)*q for b, pi, q in zip(behavior_q, greedy, q_values))
            assert sum(behavior_q) == sum(greedy) == 1
            assert corrected == sum(pi*q for pi, q in zip(greedy, q_values)) == best_value
            greedy_correction_cases += 1

    # Batch A/B values from the observed dataset, independently of the targets.
    b_returns = [F(0)] + [F(1)]*6 + [F(0)]
    b_value = sum(b_returns)/len(b_returns)
    assert b_value == F(3, 4)
    mc_a, td_a = F(0), F(0)+b_value
    assert mc_a == 0 and td_a == F(3, 4)
    q_old, reward, chosen, best = F(2), F(1), F(1), F(4)
    sarsa = q_old+alpha*(reward+gamma*chosen-q_old)
    q_learning = q_old+alpha*(reward+gamma*best-q_old)
    assert sarsa == F(198, 100) and q_learning == F(252, 100)
    # Terminal arrival has no tail; an external collection cap preserves it.
    assert q_old+alpha*(3-q_old) == F(22, 10)
    assert q_old+alpha*(3+gamma*4-q_old) == F(292, 100)
    eps = F(1, 5)
    action_probs = [1-eps+eps/4]+[eps/4]*3
    assert action_probs == [F(85, 100)]+[F(5, 100)]*3 and sum(action_probs) == 1
    assert (1-eps)/2+eps/4 == F(45, 100)
    mean = F(0)
    samples = [F(10), F(-10), F(8), F(62, 10)]
    for count, value in enumerate(samples, 1):
        mean += (value-mean)/count
        assert mean == sum(samples[:count])/count
    return {"returns": list(map(float, returns)), "every_visit_mean": 4.115,
            "n_step_targets": list(map(float, horizons)), "lambda_return": float(target),
            "frozen_td_errors": list(map(float, td_errors)), "state_traces": list(map(float, traces)),
            "forward_backward_change": float(delta_s), "general_identity_cases": identity_cases,
            "importance_sampling_expectation": float(weighted), "importance_update_forms": "equal expectation, different samples",
            "epsilon_greedy_to_greedy_correction_cases": greedy_correction_cases,
            "batch_ab": {"mc_a": float(mc_a), "td_a": float(td_a), "b": float(b_value)},
            "sarsa": float(sarsa), "q_learning": float(q_learning),
            "terminal_vs_external_cap": "passed", "epsilon_probabilities": list(map(float, action_probs))}


def normalize(text):
    return " ".join(unicodedata.normalize("NFKC", text).split())


def check_assets():
    manifest = json.loads((HERE / "assets/sources.json").read_text(encoding="utf-8"))
    path = HERE / "assets" / manifest["file"]
    assert hashlib.sha256(path.read_bytes()).hexdigest() == manifest["sha256"]
    assert manifest["physical_pdf_page"] == 19 and manifest["render_dpi"] == 300
    assert manifest["pixels"][0] >= 1000
    return {"figure_hash": "passed", "source": manifest["source_filename"], "page": 19}


def check_pdf(render):
    required = [
        ["Learning values", "incremental", "target"],
        ["Statistics", "Strong consistency", "importance sampling"],
        ["First-visit", "Every-visit", "5.23", "4.115", "Blackjack"],
        ["Driving Home", "2.52", "terminal", "random walk"],
        ["A/B", "0.75", "certainty equivalence", "Markov"],
        ["4.42", "4.7125", "19-state", "weights"],
        ["0.7425", "1.2025", "offline", "true-online"],
        ["GLIE", "0.85", "Blackjack", "improvement"],
        ["SARSA", "Windy Gridworld", "Robbins", "traces"],
        ["Q-learning", "1.98", "2.52", "Cliff Walking", "correcting from",
         "corrected expectation", "maximizing actions"],
        ["First-visit MC", "Every-visit MC", "Value iteration", "IS TD"],
        ["MC control", "n-step SARSA", "Q-learning", "Conditions matter"],
    ]
    with pymupdf.open(PDF) as doc:
        assert len(doc) == 12, f"Expected 12 pages, got {len(doc)}"
        toc = doc.get_toc()
        assert len(toc) == 12 and [entry[2] for entry in toc] == list(range(1, 13))
        details, all_text = [], []
        if render:
            (HERE / "preview").mkdir(exist_ok=True)
        for index, page in enumerate(doc):
            text = normalize(page.get_text())
            all_text.append(text)
            assert len(text) > 1200, f"Unexpectedly empty page {index+1}"
            assert "\ufffd" not in text
            for phrase in required[index]:
                # Ignore extraction gaps beside ligatures and line-break hyphens.
                compact_text = re.sub(r"[\s-]+", "", text.casefold())
                assert re.sub(r"[\s-]+", "", phrase.casefold()) in compact_text, (index+1, phrase)
            assert re.search(rf"\b{index+1}\.\s", text)
            assert page.rotation == (0 if index < 10 else 90)
            rect = page.rect
            assert abs(max(rect.width, rect.height)-841.89) < 1
            assert abs(min(rect.width, rect.height)-595.28) < 1
            spans = [s for block in page.get_text("dict")["blocks"] for line in block.get("lines", [])
                     for s in line["spans"] if s["text"].strip()]
            for span in spans:
                bounds = pymupdf.Rect(span["bbox"]) * page.rotation_matrix
                assert bounds.x0 >= 7 and bounds.y0 >= 7 and bounds.x1 <= rect.width-7 and bounds.y1 <= rect.height-7, \
                    (index+1, span["text"], list(bounds))
            roman_sizes = [s["size"] for s in spans if "LMRoman" in s["font"] and len(s["text"].strip()) > 12]
            median_size = statistics.median(roman_sizes)
            assert median_size >= (11.8 if index < 10 else 10.8), (index+1, median_size)
            assert len(page.get_images()) == (1 if index == 3 else 0)
            if render:
                page.get_pixmap(matrix=pymupdf.Matrix(1.5, 1.5)).save(HERE / "preview" / f"page_{index+1:02d}.png")
            details.append({"page": index+1, "orientation": "portrait" if index < 10 else "landscape",
                            "characters": len(text), "median_prose_font_pt": round(median_size, 2)})
        # No body text after the last table: captions/qualifications precede it.
        last = doc[-1]
        rules = [drawing["rect"] * last.rotation_matrix for drawing in last.get_drawings()]
        horizontal = [r for r in rules if r.width > 500 and r.height < 3]
        assert horizontal
        bottom = max(r.y1 for r in horizontal)
        for block in last.get_text("dict")["blocks"]:
            for line in block.get("lines", []):
                for span in line["spans"]:
                    bounds = pymupdf.Rect(span["bbox"]) * last.rotation_matrix
                    if 45 < bounds.x0 < last.rect.width-65:
                        assert bounds.y0 <= bottom+2, "Body text follows the final comparison table"
    log = (HERE / "build/model_free_notes.log").read_text(encoding="utf-8", errors="replace")
    assert not re.search(r"Overfull \\[hv]box|Missing character:", log)
    return {"pages": details, "bookmarks": len(toc), "final_table_is_last": True,
            "overfull_or_missing_characters": False}


def check_preservation():
    snapshot = ROOT / ".cache/week08-handout/original_hashes.json"
    if not snapshot.exists():
        return "Initial snapshot unavailable; compare legacy files with version control."
    baseline = json.loads(snapshot.read_text(encoding="utf-8-sig"))
    checked = 0
    for name, digest in baseline.items():
        if name.replace("\\", "/") == "week08_q_learning/PRESENTATION_PLAN.md":
            continue  # Authorized replacement: the new handout plan.
        path = ROOT / name
        assert path.exists() and hashlib.sha256(path.read_bytes()).hexdigest().lower() == digest.lower(), name
        checked += 1
    return f"All {checked} original files other than the authorized plan update retain their hashes."


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--render", action="store_true")
    args = parser.parse_args()
    report = {"status": "passed", "mathematics": check_math(), "assets": check_assets(),
              "pdf": check_pdf(args.render), "legacy_preservation": check_preservation()}
    (HERE / "build").mkdir(exist_ok=True)
    (HERE / "build/verification.json").write_text(json.dumps(report, indent=2)+"\n", encoding="utf-8")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
