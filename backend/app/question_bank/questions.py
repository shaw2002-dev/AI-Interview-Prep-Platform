
import random


QUESTION_BANK = {
    "software developer": {
        "Easy": [
            {
                "question": "What is object-oriented programming?",
                "topic": "OOP",
                "expected_keywords": ["class", "object", "inheritance", "encapsulation"]
            },
            {
                "question": "What is the difference between a list and an array?",
                "topic": "Data Structures",
                "expected_keywords": ["elements", "memory", "size", "data"]
            },
            {
                "question": "What is a database?",
                "topic": "DBMS",
                "expected_keywords": ["store", "data", "retrieve", "organize"]
            },
            {
                "question": "What is an API?",
                "topic": "API",
                "expected_keywords": ["communication", "application", "request", "response"]
            },
            {
                "question": "What is the purpose of Git?",
                "topic": "Git",
                "expected_keywords": ["version", "control", "repository", "commit"]
            }
        ],

        "Medium": [
            {
                "question": "Explain the four pillars of OOP.",
                "topic": "OOP",
                "expected_keywords": ["encapsulation", "inheritance", "polymorphism", "abstraction"]
            },
            {
                "question": "What is the difference between a stack and a queue?",
                "topic": "Data Structures",
                "expected_keywords": ["LIFO", "FIFO", "push", "pop"]
            },
            {
                "question": "Explain the concept of database normalization.",
                "topic": "DBMS",
                "expected_keywords": ["redundancy", "tables", "normalization", "relationships"]
            },
            {
                "question": "What is the difference between authentication and authorization?",
                "topic": "Security",
                "expected_keywords": ["identity", "permission", "access", "verification"]
            },
            {
                "question": "Explain how REST APIs work.",
                "topic": "API",
                "expected_keywords": ["HTTP", "GET", "POST", "request", "response"]
            }
        ],

        "Hard": [
            {
                "question": "Explain time complexity and Big O notation.",
                "topic": "Data Structures",
                "expected_keywords": ["complexity", "time", "space", "algorithm"]
            },
            {
                "question": "How would you design a scalable backend system?",
                "topic": "System Design",
                "expected_keywords": ["scalability", "database", "load balancing", "caching"]
            },
            {
                "question": "Explain database indexing and its trade-offs.",
                "topic": "DBMS",
                "expected_keywords": ["index", "query", "performance", "storage"]
            },
            {
                "question": "What is multithreading and why is it useful?",
                "topic": "Operating Systems",
                "expected_keywords": ["thread", "concurrency", "parallel", "execution"]
            },
            {
                "question": "Explain how caching improves application performance.",
                "topic": "System Design",
                "expected_keywords": ["cache", "memory", "latency", "performance"]
            }
        ]
    },

    "android developer": {
        "Easy": [
            {
                "question": "What is an Activity in Android?",
                "topic": "Android",
                "expected_keywords": ["screen", "lifecycle", "user interface"]
            },
            {
                "question": "What is an Intent?",
                "topic": "Android",
                "expected_keywords": ["communication", "activity", "component"]
            },
            {
                "question": "What is Kotlin?",
                "topic": "Kotlin",
                "expected_keywords": ["language", "JVM", "Android"]
            }
        ],

        "Medium": [
            {
                "question": "Explain the Android Activity lifecycle.",
                "topic": "Android",
                "expected_keywords": ["onCreate", "onStart", "onResume", "onDestroy"]
            },
            {
                "question": "What is the difference between ViewModel and Activity?",
                "topic": "Android",
                "expected_keywords": ["lifecycle", "UI", "data", "configuration"]
            },
            {
                "question": "What are Kotlin coroutines?",
                "topic": "Kotlin",
                "expected_keywords": ["asynchronous", "suspend", "concurrency"]
            }
        ],

        "Hard": [
            {
                "question": "How would you optimize Android application performance?",
                "topic": "Android",
                "expected_keywords": ["memory", "profiling", "background", "performance"]
            },
            {
                "question": "Explain dependency injection in Android.",
                "topic": "Android Architecture",
                "expected_keywords": ["dependencies", "injection", "testing", "decoupling"]
            },
            {
                "question": "How do you handle background tasks in Android?",
                "topic": "Android",
                "expected_keywords": ["WorkManager", "background", "thread", "lifecycle"]
            }
        ]
    },

    "flutter developer": {
        "Easy": [
            {
                "question": "What is Flutter?",
                "topic": "Flutter",
                "expected_keywords": ["framework", "Dart", "cross-platform"]
            },
            {
                "question": "What is a Widget in Flutter?",
                "topic": "Flutter",
                "expected_keywords": ["UI", "widget", "interface"]
            },
            {
                "question": "What is the difference between StatelessWidget and StatefulWidget?",
                "topic": "Flutter",
                "expected_keywords": ["state", "immutable", "mutable", "rebuild"]
            }
        ],

        "Medium": [
            {
                "question": "Explain the Flutter widget lifecycle.",
                "topic": "Flutter",
                "expected_keywords": ["initState", "build", "dispose", "lifecycle"]
            },
            {
                "question": "What is state management in Flutter?",
                "topic": "Flutter",
                "expected_keywords": ["state", "GetX", "Provider", "Riverpod"]
            },
            {
                "question": "How do you integrate Firebase Authentication in Flutter?",
                "topic": "Firebase",
                "expected_keywords": ["authentication", "Firebase", "login", "token"]
            }
        ],

        "Hard": [
            {
                "question": "How would you optimize a Flutter application's performance?",
                "topic": "Flutter",
                "expected_keywords": ["rebuild", "memory", "performance", "profiling"]
            },
            {
                "question": "Explain how Flutter communicates with native Android code.",
                "topic": "Flutter",
                "expected_keywords": ["platform channel", "native", "method channel"]
            },
            {
                "question": "How would you structure a large Flutter application?",
                "topic": "Architecture",
                "expected_keywords": ["architecture", "separation", "controller", "reusability"]
            }
        ]
    }
}


def get_questions(job_role: str, difficulty: str, total_questions: int):
    """
    Returns locally stored interview questions
    based on job role and difficulty.
    """

    role = job_role.strip().lower()

    # Find matching job role
    selected_role = None

    for available_role in QUESTION_BANK:
        if available_role in role or role in available_role:
            selected_role = available_role
            break

    # Use general software developer questions
    if selected_role is None:
        selected_role = "software developer"

    questions = QUESTION_BANK[selected_role].get(difficulty)

    if questions is None:
        raise ValueError("Invalid difficulty level.")

    if total_questions > len(questions):
        raise ValueError(
            f"Only {len(questions)} questions are available "
            f"for {selected_role} at {difficulty} difficulty."
        )

    selected_questions = random.sample(
        questions,
        total_questions
    )

    result = []

    for index, question in enumerate(selected_questions, start=1):
        result.append({
            "question_number": index,
            "question": question["question"],
            "topic": question["topic"],
            "expected_keywords": question["expected_keywords"]
        })

    return result


def get_resume_questions(
    difficulty: str,
    total_questions: int,
    resume_skills: list
):
    """
    Select questions across all job roles based on resume skills.
    Prioritizes questions relevant to identified skills.
    """

    if difficulty not in ["Easy", "Medium", "Hard"]:
        raise ValueError("Invalid difficulty level.")

    # Collect questions from every job role
    all_questions = []

    for role_questions in QUESTION_BANK.values():
        all_questions.extend(
            role_questions.get(difficulty, [])
        )

    if total_questions > len(all_questions):
        raise ValueError(
            f"Only {len(all_questions)} questions are available "
            f"at {difficulty} difficulty across the question bank."
        )

    # Normalize resume skills
    skills = [
        skill.lower().strip()
        for skill in resume_skills
        if isinstance(skill, str) and skill.strip()
    ]

    matched_questions = []
    remaining_questions = []

    # Match questions against resume skills
    for question in all_questions:

        searchable_text = (
            question["question"] + " "
            + question["topic"] + " "
            + " ".join(question["expected_keywords"])
        ).lower()

        is_relevant = any(
            skill in searchable_text
            for skill in skills
        )

        if is_relevant:
            matched_questions.append(question)
        else:
            remaining_questions.append(question)

    # Select matching questions first
    selected = random.sample(
        matched_questions,
        min(total_questions, len(matched_questions))
    )

    # Fill remaining slots from the question bank
    remaining_count = total_questions - len(selected)

    if remaining_count > 0:
        selected.extend(
            random.sample(remaining_questions, remaining_count)
        )

    random.shuffle(selected)

    return [
        {
            "question_number": index,
            "question": question["question"],
            "topic": question["topic"],
            "expected_keywords": question["expected_keywords"]
        }
        for index, question in enumerate(selected, start=1)
    ]


def get_targeted_questions(
    topics: list,
    difficulty: str,
    total_questions: int
):
    """
    Generate questions matching multiple weak topics
    using the local question bank.
    """

    normalized_topics = [
        topic.strip().lower()
        for topic in topics
        if topic and topic.strip()
    ]

    if not normalized_topics:
        raise ValueError("At least one valid topic is required.")

    if difficulty not in ["Easy", "Medium", "Hard"]:
        raise ValueError("Invalid difficulty level.")

    matching_questions = []

    for role_questions in QUESTION_BANK.values():
        questions = role_questions.get(difficulty, [])

        for question in questions:
            searchable_text = (
                question["question"] + " "
                + question["topic"] + " "
                + " ".join(question["expected_keywords"])
            ).lower()

            is_relevant = any(
                topic in searchable_text
                for topic in normalized_topics
            )

            if is_relevant and question not in matching_questions:
                matching_questions.append(question)

    if not matching_questions:
        raise ValueError(
            f"No questions available for the selected topics "
            f"at {difficulty} difficulty."
        )

    if total_questions > len(matching_questions):
        raise ValueError(
            f"Only {len(matching_questions)} questions are available "
            f"for the selected topics at {difficulty} difficulty."
        )

    selected_questions = random.sample(
        matching_questions,
        total_questions
    )

    return [
        {
            "question_number": index,
            "question": question["question"],
            "topic": question["topic"],
            "expected_keywords": question["expected_keywords"]
        }
        for index, question in enumerate(selected_questions, start=1)
    ]