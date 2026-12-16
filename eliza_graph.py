"""A minimal LangGraph chatbot that replies with NLTK's ELIZA.

No language model and no API key: the single graph node hands the latest
user message to ELIZA's pattern matcher and appends its reply.
"""

from langchain_core.messages import AIMessage, HumanMessage
from langgraph.checkpoint.memory import InMemorySaver
from langgraph.graph import START, END, MessagesState, StateGraph
from nltk.chat.eliza import eliza_chatbot
from nltk.chat.util import Chat

FALLBACK_REPLY = "Please, tell me more."


def build_graph(chatbot: Chat = eliza_chatbot, checkpointer=None):
    """Build and compile a one-node graph that replies using ``chatbot``."""

    def eliza(state: MessagesState) -> dict:
        user_text = state["messages"][-1].content
        # ELIZA echoes trailing punctuation into its reply ("a nap.?"), so strip it.
        user_text = user_text.rstrip(".! \t\n")
        reply = (chatbot.respond(user_text) if user_text else None) or FALLBACK_REPLY
        return {"messages": [AIMessage(content=reply)]}

    builder = StateGraph(MessagesState)
    builder.add_node("eliza", eliza)
    builder.add_edge(START, "eliza")
    builder.add_edge("eliza", END)
    return builder.compile(checkpointer=checkpointer)


def main() -> None:
    """Chat with ELIZA in the terminal. Type 'quit' or press Ctrl-D to stop."""
    graph = build_graph(checkpointer=InMemorySaver())
    config = {"configurable": {"thread_id": "terminal"}}
    print("ELIZA: Hello. How are you feeling today? (type 'quit' to exit)")
    while True:
        try:
            text = input("> ").strip()
        except (EOFError, KeyboardInterrupt):
            print()
            break
        if text.lower() == "quit":
            break
        if not text:
            continue
        result = graph.invoke({"messages": [HumanMessage(content=text)]}, config)
        print(f"ELIZA: {result['messages'][-1].content}")
    print("ELIZA: Goodbye.")


if __name__ == "__main__":
    main()
