"""Check the RTDP/MCTS companion; optionally render its six pages.

Requires PyMuPDF. Generated review files go into ignored build/ and preview/.
The numerical examples are review checks, not an executable classroom demo.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
from pathlib import Path
import re
import statistics
import unicodedata

import pymupdf


HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent


def check_calculations():
    def ucb(mean, parent_count, count, c=0.5):
        return math.inf if count == 0 else mean + c * math.sqrt(math.log(parent_count) / count)

    assert math.isinf(ucb(0, 0, 0))  # No log(0) or division by zero.
    scores = [ucb(q, 10, n) for q, n in zip((0.7, 0.4, 0.1), (6, 2, 2))]
    assert [round(x, 2) for x in scores] == [1.01, 0.94, 0.64]
    assert scores.index(max(scores)) == 0
    lower_scores = [ucb(q, 3, n) for q, n in zip((0.8, 0.5), (2, 1))]
    assert [round(x, 2) for x in lower_scores] == [1.17, 1.02]
    assert lower_scores.index(max(lower_scores)) == 0
    # The lecture supplies the old statistics; the handout adds one return-1 sample.
    example_root_counts = [6, 2, 2]
    example_child_counts = [2, 1]
    example_root_counts[0] += 1
    example_child_counts[0] += 1
    a1_mean = 0.7 + (1 - 0.7) / example_root_counts[0]
    b1_mean = 0.8 + (1 - 0.8) / example_child_counts[0]
    assert sum(example_root_counts) == 11 and sum(example_child_counts) == 4
    assert math.isclose(a1_mean, (6 * 0.7 + 1) / 7)
    assert math.isclose(b1_mean, (2 * 0.8 + 1) / 3)
    assert round(a1_mean, 2) == 0.74 and round(b1_mean, 2) == 0.87

    def running_averages(returns):
        count, mean, trace = 0, 0.0, []
        for value in returns:
            count += 1
            mean += (value - mean) / count
            trace.append(mean)
            assert math.isclose(mean, statistics.mean(returns[:count]), abs_tol=1e-12)
        return trace

    assert running_averages([10, -10]) == [10, 0]
    traces = running_averages([10, -10, 8, 6.2, 0, -3])

    # Backpropagate several tree paths. Leaf rollout is terminal continuation 0.
    stats = {}

    def propagate(path, continuation=0.0, gamma=0.9):
        g, returns_from_nodes = continuation, {}
        for node, action, reward in reversed(path):
            g = reward + gamma * g
            row = stats.setdefault(node, {"N": 0, "actions": {}})
            record = row["actions"].setdefault(action, {"N": 0, "Q": 0.0})
            row["N"] += 1
            record["N"] += 1
            record["Q"] += (g - record["Q"]) / record["N"]
            returns_from_nodes[node] = g
        return returns_from_nodes

    path = [("root", "safe", -1), ("detour", "finish", 8)]
    returns = propagate(path)
    assert math.isclose(returns["root"], 6.2)
    assert returns["detour"] == 8
    propagate(path)
    propagate([("root", "risky", 10)])
    propagate([("root", "risky", -10)])
    for row in stats.values():
        assert row["N"] == sum(a["N"] for a in row["actions"].values())
    assert stats["root"]["N"] == 4 and stats["detour"]["N"] == 2
    assert stats["root"]["actions"]["risky"] == {"N": 2, "Q": 0.0}
    assert math.isclose(stats["root"]["actions"]["safe"]["Q"], 6.2)

    # A nonterminal rollout continuation must be discounted on every tree edge.
    continuation_returns = propagate([("new_root", "a", 2), ("child", "b", 3)], 4)
    assert math.isclose(continuation_returns["child"], 3 + 0.9 * 4)
    assert math.isclose(continuation_returns["new_root"], 2 + 0.9 * 3 + 0.9 ** 2 * 4)

    # Model expectations differ from a sampled outcome; horizon cutoff matters.
    risky_expectation = 0.8 * 10 + 0.2 * -10
    assert math.isclose(risky_expectation, 6)
    assert risky_expectation not in (10, -10)
    assert -1 + 0.9 * 0 == -1 and math.isclose(-1 + 0.9 * 8, 6.2)
    return {"ucb_example_scores": scores, "unvisited_action_first": "passed",
            "worked_run_child_ucb": lower_scores,
            "worked_run_after": {"root_visits": 11, "s1_visits": 4,
                                 "a1_visits": 7, "a1_mean": a1_mean,
                                 "b1_visits": 3, "b1_mean": b1_mean},
            "two_return_average_trace": [10, 0],
            "running_average_matches_batch_mean": traces,
            "two_edge_return_by_node": returns,
            "rollout_continuation_discounting": continuation_returns,
            "visit_count_conservation": "passed",
            "full_expectation_versus_sample": risky_expectation}


def check_assets():
    manifest = json.loads((HERE / "assets/sources.json").read_text())
    assert manifest["render_dpi"] == 300
    assert [(c["printed_slide"], c["physical_pdf_page"]) for c in manifest["crops"]] == [(7, 7), (45, 47), (47, 49)]
    for crop in manifest["crops"]:
        path = HERE / "assets" / crop["file"]
        assert hashlib.sha256(path.read_bytes()).hexdigest() == crop["sha256"]
        assert crop["pixels"][0] >= 1000
    return {"source_sha256": manifest["source_sha256"],
            "slide_page_mapping": [[7, 7], [45, 47], [47, 49]],
            "asset_hashes": "passed", "render_dpi": 300}


def normalize(text):
    return re.sub(r"\s+", " ", unicodedata.normalize("NFKC", text))


def check_pdf(render):
    pdf = pymupdf.open(HERE.parent / "RTDP_AND_MCTS_BOARD_NOTES.pdf")
    assert len(pdf) == 6, f"Expected six pages, got {len(pdf)}"
    texts, details = [], []
    if render:
        (HERE / "preview").mkdir(exist_ok=True)
    for i, page in enumerate(pdf):
        assert abs(page.rect.width - 595.276) < 1 and abs(page.rect.height - 841.89) < 1
        text = page.get_text()
        assert re.search(rf"\b{i+1}\.\s", text)
        assert "Lecture 12" in text
        spans = [s for b in page.get_text("dict")["blocks"] if "lines" in b
                 for line in b["lines"] for s in line["spans"] if s["text"].strip()]
        assert all(8 < s["bbox"][0] < s["bbox"][2] < page.rect.width - 8
                   and 8 < s["bbox"][1] < s["bbox"][3] < page.rect.height - 8
                   for s in spans), f"Text crosses page bounds on page {i+1}"
        text = normalize(text)
        texts.append(text)
        images = page.get_images(full=True)
        if i in (0, 1, 4):
            assert len(images) == 1 and images[0][2] >= 1000
            bounds = page.get_image_rects(images[0][0])
            assert len(bounds) == 1
            assert bounds[0].x0 >= 55 and bounds[0].x1 <= page.rect.width - 55
        else:
            assert not images, f"Algorithms should be selectable vector text on page {i+1}"
        details.append({"page": i+1, "text_characters": len(text), "images": len(images)})
        if render:
            page.get_pixmap(matrix=pymupdf.Matrix(1.5, 1.5)).save(
                HERE / "preview" / f"page_{i+1:02d}.png")

    assert "full Bellman optimality backup" in texts[0]
    assert "sampled trial" in texts[0] and "optimistic" in texts[0]
    for phase in ("Selection", "Expansion", "Simulation / rollout", "Backpropagation"):
        assert phase in texts[1]
    assert "Browne et al." in texts[1]
    for title in ("Algorithm: Selection", "Algorithm: Expansion", "UCB action-selection rule"):
        assert title in texts[2]
    for title in ("Algorithm: Rollout", "Algorithm: Backpropagation"):
        assert title in texts[3]
    for phase in ("Selection.", "Expansion.", "Rollout.", "Backpropagation."):
        assert phase in texts[4]
    assert "TA assumptions" in texts[4] and "0.74" in texts[4] and "0.87" in texts[4]
    for method in ("VI", "MPI", "RTDP", "MCTS / UCT"):
        assert method in texts[5]
    assert not re.search(r"\bPI\b", texts[5]), "Keep MPI without a separate PI comparison row"
    # Only the table and usual page furniture may appear on the final page.
    last_page = pdf[-1]
    rules = [d["rect"] for d in last_page.get_drawings()
             if d["rect"].width > 200 and d["rect"].y0 > 120]
    assert rules, "Expected comparison table rules"
    table_bottom = max(r.y1 for r in rules)
    for b in last_page.get_text("dict")["blocks"]:
        for line in b.get("lines", []):
            for span in line["spans"]:
                if span["text"].strip():
                    assert not (table_bottom + 1 < span["bbox"][1] < last_page.rect.height - 55), \
                        "Unexpected text below the final comparison table"
    assert "generative" in texts[1].lower()
    assert re.search(r"most-\s*visited root action", texts[1])
    return details


def check_existing():
    path = ROOT / ".cache/week06-search-build/existing_hashes.json"
    if not path.exists():
        return "Initial-build hash snapshot unavailable; compare existing materials with version control."
    baseline = json.loads(path.read_text(encoding="utf-8-sig"))
    for item in baseline:
        original = Path(item["path"])
        assert original.exists(), f"Existing file removed: {original}"
        assert hashlib.sha256(original.read_bytes()).hexdigest().lower() == item["sha256"].lower(), original
    return f"All {len(baseline)} pre-existing Week 6 material files retain their SHA256 hashes."


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--render", action="store_true")
    args = parser.parse_args()
    report = {"calculations": check_calculations(), "assets": check_assets(),
              "pages": check_pdf(args.render), "existing_materials": check_existing(),
              "status": "passed"}
    (HERE / "build").mkdir(exist_ok=True)
    (HERE / "build/verification.json").write_text(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
