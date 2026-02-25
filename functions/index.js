const functions = require("firebase-functions");
const cors = require("cors")({ origin: true });

// Mock AI function for free testing
exports.learnEaseAI = functions.https.onRequest((req, res) => {
  cors(req, res, () => {
    const { notes, action } = req.body;

    if (!notes || !action) {
      res.status(400).json({ reply: "Please provide notes and action." });
      return;
    }

    // Simple mock replies
    let reply = "";
    if (action === "summary") {
      reply = `Mock Summary: These are the main points of your notes: ${notes.substring(0, 50)}...`;
    } else if (action === "important") {
      reply = `Mock Important Points: Focus on the key parts of your notes: ${notes.substring(0, 50)}...`;
    } else if (action === "questions") {
      reply = `Mock Questions:\n1. Question based on notes\n2. Another question\n3. One more question`;
    } else {
      reply = "Mock AI: Action not recognized.";
    }

    res.json({ reply });
  });
});
