## Vector DB Use Case

Traditional keyword-based search would be insufficient for a legal contract search system — a vector database is essential.

Keyword search operates on exact string matching. If a lawyer searches for "termination clauses," the system returns only passages containing those literal words. But contract language is diverse. A real termination clause might read: "Either party may dissolve this agreement by providing thirty days' written notice," or "This contract shall become void upon material breach." Neither passage contains "termination," yet both are precisely what the lawyer needs. A keyword system misses both entirely.

Legal contracts also rely on synonyms and domain-specific paraphrases — "indemnification," "hold harmless," and "liability waiver" are related concepts that a lawyer searching for one may need. Cross-referencing all possible synonyms manually across 500 pages is impractical.

A vector database solves this through semantic search. The workflow is: split the contract into meaningful chunks (paragraphs or sections), convert each chunk to a high-dimensional embedding vector using a language model such as `all-MiniLM-L6-v2` or a legal-domain fine-tuned model, and store these vectors in a database like Pinecone or Weaviate. When the lawyer types a question in plain English, that query is also embedded, and a nearest-neighbor search retrieves semantically similar passages — regardless of exact wording.

This approach captures intent rather than keywords, generalizes across contract types and jurisdictions, and ranks results by relevance — giving lawyers fewer missed clauses, faster due diligence, and lower risk of costly oversights.
