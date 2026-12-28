"""Writes MarketplaceHiddenContactDetection/Config/StreamConfig.swift.

Only the public API key and per-user tokens go into the app. The API secret
stays in .stream/creds.yaml and is never read here.

Usage, from the repo root:
  TOKENS_FILE=/path/to/tokens.txt python3 TestAssets/generate_stream_config.py
"""
import os
import re

api_key = re.search(r"strm_pk_\w+", open(".stream/creds.yaml").read()).group(0)
tokens = dict(
    line.strip().split("=", 1)
    for line in open(os.environ.get("TOKENS_FILE", "/tmp/mkt_tokens.txt"))
    if "=" in line
)

USERS = [
    ("maya_seller", "Maya Chen", "https://randomuser.me/api/portraits/women/44.jpg", "seller", "Mission District, San Francisco"),
    ("kofi_seller", "Kofi Mensah", "https://randomuser.me/api/portraits/men/32.jpg", "seller", "Oakland, CA"),
    ("jordan_buyer", "Jordan Lee", "https://randomuser.me/api/portraits/men/46.jpg", "buyer", "Berkeley, CA"),
    ("amara_buyer", "Amara Okafor", "https://randomuser.me/api/portraits/women/65.jpg", "buyer", "San Jose, CA"),
]

entries = "\n".join(
    f"""        DemoUser(
            id: "{uid}",
            name: "{name}",
            imageURL: URL(string: "{image}"),
            role: .{role},
            location: "{location}",
            token: "{tokens[uid]}"
        ),"""
    for uid, name, image, role, location in USERS
)

swift = f"""import Foundation

/// Demo configuration. Tokens are non-expiring user tokens minted with the Stream CLI.
/// In production, fetch tokens from your backend with a `TokenProvider` instead.
enum StreamConfig {{
    static let apiKey = "{api_key}"

    static let demoUsers: [DemoUser] = [
{entries}
    ]
}}
"""

path = "MarketplaceHiddenContactDetection/Config/StreamConfig.swift"
os.makedirs(os.path.dirname(path), exist_ok=True)
open(path, "w").write(swift)
print("wrote", path)
