
import os
import yaml

from pathlib import Path
from groq import Groq
from langchain_groq import ChatGroq
from langgraph.prebuilt import create_react_agent
from langgraph.checkpoint.memory import MemorySaver
from agent.schemas import RAGResponse


PROMPTS_DIR = Path(__file__).parent / "prompts"


def load_prompt(filename: str) -> str:
    """Загружает системный промпт из YAML-файла."""
    path = PROMPTS_DIR / filename

    with open(path, "r", encoding="utf-8") as file:
        data = yaml.safe_load(file)

    return data["system_prompt"]


def get_langchain_llm():
    """Создаёт LLM для LangGraph-агентов."""
    return ChatGroq(
        model=os.getenv("GROQ_MODEL", "openai/gpt-oss-20b"),
        temperature=0,
        api_key=os.getenv("GROQ_API_KEY"),
    )

def generate_answer(user_message: str) -> RAGResponse:
    """
    Генерирует ответ для RAG на основе вопроса
    и контекста найденных документов.
    Использует отдельный analysis_prompt.yaml.
    """

    client = Groq(api_key=os.getenv("GROQ_API_KEY"))

    system_prompt = load_prompt("analysis_prompt.yaml")

    response = client.chat.completions.create(
        model=os.getenv("GROQ_MODEL", "openai/gpt-oss-20b"),
        messages=[
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": user_message},
        ],
        temperature=0,
        response_format={"type": "json_object"},
    )

    content = response.choices[0].message.content
    print("\n=== RAW LLM RESPONSE ===")
    print(repr(content))
    print("========================\n")
    return RAGResponse.model_validate_json(content)


def create_bank_agent(llm):
    """Создаёт внутреннего ReAct-агента для работы с банковскими картами."""
    from agent.tools.bank_tool import get_cards, block_card

    bank_prompt = load_prompt("bank_prompt.yaml")

    return create_react_agent(
        model=llm,
        tools=[get_cards, block_card],
        prompt=bank_prompt,
        checkpointer=MemorySaver(),
    )


def create_bank_assistant_tool(llm):
    """
    Создаёт инструмент для главного агента.
    Внутри него запускается отдельный банковский ReAct-агент.
    """
    from langchain_core.tools import tool

    bank_agent = create_bank_agent(llm)

    @tool
    def bank_assistant(request: str) -> str:
        """
        Помогает пользователю просматривать банковские карты
        и блокировать их.
        """
        print(">>> called bank_assistant")

        result = bank_agent.invoke(
            {
                "messages": [
                    {"role": "user", "content": request}
                ]
            },
            config={"configurable": {"thread_id": "bank_demo"}},
        )

        return result["messages"][-1].content

    return bank_assistant


def create_main_agent(docs, bm25_index):
    """Создаёт главного FRAUDI-агента, который выбирает нужный инструмент."""
    from agent.tools.rag_tool import get_rag_tool

    llm = get_langchain_llm()

    rag_tool = get_rag_tool(docs, bm25_index)
    bank_tool = create_bank_assistant_tool(llm)

    router_prompt = load_prompt("main_prompt.yaml")

    return create_react_agent(
        model=llm,
        tools=[rag_tool, bank_tool],
        prompt=router_prompt,
        checkpointer=MemorySaver(),
    )
