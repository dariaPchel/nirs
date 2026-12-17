# agent/tools/rag_tool.py

import json

from langchain_core.tools import tool

from rag.rag import run_rag


def get_rag_tool(docs: dict, bm25_index: dict):
    """
    Создаёт инструмент, который обращается к существующему RAG.

    BM25 и алгоритм поиска здесь не реализуются повторно:
    используется уже существующий run_rag().
    """

    @tool
    def analyze_fraud(question: str) -> str:
        """
        Анализирует описание ситуации пользователя
        на предмет признаков онлайн-мошенничества.

        Использует существующую базу документов и BM25.
        """
        print(">>> called analyze_fraud")

        result = run_rag(
            question=question,
            docs=docs,
            bm25_index=bm25_index,
            k=3,
        )

        response = {
            "answer": result["answer"],
            "sources": [
                {
                    "id": source["id"],
                    "schema": source["schema"],
                }
                for source in result.get("sources", [])
            ],
        }

        return json.dumps(response, ensure_ascii=False)

    return analyze_fraud
