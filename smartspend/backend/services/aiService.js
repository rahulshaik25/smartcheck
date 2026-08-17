const axios = require('axios');

function buildFallbackInsights(summary) {
  const highestCategory = Object.entries(summary.byCategory || {}).sort((a, b) => b[1] - a[1])[0];

  return {
    summary: `Your spending this month is ₹${Number(summary.total || 0).toFixed(2)}.`,
    insights: [
      highestCategory
        ? `${highestCategory[0]} is your highest spending category.`
        : 'You have not added any spending yet.',
      'Review your recent expenses to spot unnecessary repeating costs.',
      'Consider creating a monthly budget for your top spending category.',
    ],
  };
}

async function analyzeSpending(userId, summary) {
  const safeSummary = summary || { total: 0, byCategory: {}, count: 0 };

  if (!process.env.AI_API_KEY || !process.env.AI_API_URL) {
    return buildFallbackInsights(safeSummary);
  }

  const categoryText = Object.entries(safeSummary.byCategory || {})
    .map(([category, amount]) => `${category}: ₹${Number(amount).toFixed(2)}`)
    .join(', ') || 'No expenses yet.';

  const prompt = `User ID: ${userId}. Analyze this spending summary for a simple monthly review. Total: ₹${Number(safeSummary.total || 0).toFixed(2)}. Categories: ${categoryText}. Give 3 short actionable insights in plain English.`;

  try {
    const response = await axios.post(
      process.env.AI_API_URL,
      {
        model: 'gpt-4o-mini',
        messages: [
          {
            role: 'system',
            content: 'You are a spending coach. Give concise, practical advice based on the provided expenses summary.',
          },
          { role: 'user', content: prompt },
        ],
        temperature: 0.5,
      },
      {
        headers: {
          Authorization: `Bearer ${process.env.AI_API_KEY}`,
          'Content-Type': 'application/json',
        },
      }
    );

    const content = response.data?.choices?.[0]?.message?.content || '';
    const lines = content
      .split(/\n|\.|\!/)
      .map((line) => line.trim())
      .filter(Boolean)
      .slice(0, 3);

    return {
      summary: `Your spending this month is ₹${Number(safeSummary.total || 0).toFixed(2)}.`,
      insights: lines.length ? lines : [
        'Your spending is within a manageable range for this month.',
        'Review your top category to reduce non-essential costs.',
        'Try setting a monthly cap for food and shopping.',
      ],
    };
  } catch (error) {
    return buildFallbackInsights(safeSummary);
  }
}

module.exports = { analyzeSpending };
