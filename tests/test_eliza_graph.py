"""Tests for the ELIZA graph.

ELIZA picks one of several replies at random for each pattern. To keep the
tests deterministic, they use a copy of ELIZA's rules with only the first
reply kept for each pattern, so every input has exactly one possible output.
"""

import pytest
from langchain_core.messages import AIMessage, HumanMessage
from langgraph.checkpoint.memory import InMemorySaver
from nltk.chat.eliza import pairs, reflections
from nltk.chat.util import Chat

from eliza_graph import FALLBACK_REPLY, build_graph


@pytest.fixture
def first_reply_eliza() -> Chat:
    return Chat([(pattern, replies[:1]) for pattern, replies in pairs], reflections)


@pytest.fixture
def graph(first_reply_eliza):
    return build_graph(first_reply_eliza)


def reply_to(graph, text: str) -> str:
    result = graph.invoke({"messages": [HumanMessage(content=text)]})
    return result["messages"][-1].content


@pytest.mark.parametrize(
    ("text", "expected"),
    [
        ("I need a holiday", "Why do you need a holiday?"),
        # Reflections swap first and second person ("my" becomes "your").
        ("I need my coffee", "Why do you need your coffee?"),
        ("Hello", "Hello... I'm glad you could drop by today."),
        # The catch-all pattern answers anything else.
        ("zzz", "Please tell me more."),
    ],
)
def test_replies_with_eliza(graph, text, expected):
    assert reply_to(graph, text) == expected


def test_appends_one_ai_message(graph):
    result = graph.invoke({"messages": [HumanMessage(content="Hello")]})
    assert [type(m) for m in result["messages"]] == [HumanMessage, AIMessage]


def test_falls_back_when_no_pattern_matches():
    graph = build_graph(Chat([(r"only this", ("Matched.",))]))
    assert reply_to(graph, "something else") == FALLBACK_REPLY


def test_checkpointer_keeps_conversation_history(first_reply_eliza):
    graph = build_graph(first_reply_eliza, checkpointer=InMemorySaver())
    config = {"configurable": {"thread_id": "test"}}
    graph.invoke({"messages": [HumanMessage(content="Hello")]}, config)
    result = graph.invoke({"messages": [HumanMessage(content="I need sleep")]}, config)
    assert [m.content for m in result["messages"]] == [
        "Hello",
        "Hello... I'm glad you could drop by today.",
        "I need sleep",
        "Why do you need sleep?",
    ]


def test_default_graph_reply_is_one_of_elizas_choices():
    # The real, randomised bot: check membership rather than an exact reply.
    reply = reply_to(build_graph(), "I need a holiday")
    assert reply in {
        "Why do you need a holiday?",
        "Would it really help you to get a holiday?",
        "Are you sure you need a holiday?",
    }


@pytest.mark.parametrize(
    ("text", "expected"),
    [
        ("I need a nap.", "Why do you need a nap?"),
        ("I need a nap!", "Why do you need a nap?"),
        ("I need a nap!!. ", "Why do you need a nap?"),
    ],
)
def test_trailing_punctuation_is_stripped(graph, text, expected):
    assert reply_to(graph, text) == expected


@pytest.mark.parametrize("text", [".", "!", "...", "!!!", " . ! "])
def test_punctuation_only_input_gets_fallback(graph, text):
    assert reply_to(graph, text) == FALLBACK_REPLY
