# langgraph-lab
Experiments with LangGraph

## ELIZA chatbot

`eliza_graph.py` is a minimal LangGraph chatbot with a single node that
replies using [NLTK's ELIZA](https://www.nltk.org/api/nltk.chat.eliza.html).
It needs no language model and no API key.

Install it, with the test dependencies, in a virtual environment:

```sh
python3 -m venv .venv
source .venv/bin/activate
pip install -e ".[test]"
```

Chat in the terminal (type `quit` or press Ctrl-D to stop):

```sh
eliza-chat        # or: python eliza_graph.py
```

Run the tests:

```sh
pytest
```

ELIZA picks among several replies at random, so the tests use a copy of its
rules that keeps only the first reply for each pattern.
