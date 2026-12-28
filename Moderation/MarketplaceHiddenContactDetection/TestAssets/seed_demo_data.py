"""Seeds listings and buyer/seller conversations through the client API.

Every request uses a user token, so the moderation policies run on the seed
data exactly as they do in the app. The API secret is never needed.

Usage, from the repo root:
  TOKENS_FILE=/path/to/tokens.txt python3 TestAssets/seed_demo_data.py
The tokens file holds one `user_id=<jwt>` line per demo user.
"""
import json
import mimetypes
import os
import re
import time
import urllib.request
import uuid

BASE = "https://chat.stream-io-api.com"
API_KEY = re.search(r"strm_pk_\w+", open(".stream/creds.yaml").read()).group(0)
TOKENS = dict(
    line.strip().split("=", 1)
    for line in open(os.environ.get("TOKENS_FILE", "/tmp/mkt_tokens.txt"))
    if "=" in line
)

LISTINGS = [
    # (listing_id, seller, photo, title, price, category, condition, description)
    ("bike-maya", "maya_seller", "bike.jpg", "Vintage steel road bike, 56cm", 280, "Sports & Outdoors", "Good",
     "Lugged steel frame, 12-speed, new brake pads and bar tape. Tuned up last month. Great city commuter."),
    ("mixer-maya", "maya_seller", "mixer.jpg", "KitchenAid Artisan stand mixer", 220, "Home & Kitchen", "Like new",
     "5 qt bowl, dough hook, whisk and paddle included. Used a handful of times, works perfectly."),
    ("chair-maya", "maya_seller", "chair.jpg", "Grey lounge armchair", 140, "Furniture", "Good",
     "Comfy mid-century style armchair with solid wood legs. Smoke-free home. Pickup only."),
    ("guitar-maya", "maya_seller", "guitar.jpg", "Ibanez Artist hollow-body guitar", 650, "Musical Instruments", "Excellent",
     "Sunburst finish, plays beautifully, recently set up with fresh strings. Hard case included."),
    ("sofa-kofi", "kofi_seller", "sofa.jpg", "Black leather 3-seat sofa", 450, "Furniture", "Good",
     "Genuine leather, tufted back, no tears. Moving out, must go this month."),
    ("console-kofi", "kofi_seller", "console.jpg", "Nintendo Switch with dock and Joy-Cons", 190, "Electronics", "Like new",
     "Console, dock, both Joy-Cons, grip and charger. Factory reset and ready to go."),
    ("phone-kofi", "kofi_seller", "phone.jpg", "iPhone XR 64GB, red, unlocked", 210, "Electronics", "Good",
     "Battery health 89 percent, small scuff on the frame, screen is perfect. Comes with a case."),
]

LOCATIONS = {"maya_seller": "Mission District, San Francisco", "kofi_seller": "Oakland, CA"}

CONVERSATIONS = [
    ("bike-maya", "jordan_buyer", [
        ("jordan_buyer", "Hi Maya! Is the road bike still available?"),
        ("maya_seller", "Yes it is! The frame is 56cm and it was tuned up last month."),
        ("jordan_buyer", "Could you do $250 if I pick it up Saturday morning?"),
        ("maya_seller", "Let's meet in the middle at $265. Saturday at 10 works for me."),
    ]),
    ("sofa-kofi", "amara_buyer", [
        ("amara_buyer", "Hi Kofi, is the sofa from a pet-free home?"),
        ("kofi_seller", "Yes, no pets and no smoking."),
        ("amara_buyer", "Great. Could I come see it Sunday afternoon?"),
        ("kofi_seller", "Sure, 2pm works."),
    ]),
    ("phone-kofi", "jordan_buyer", [
        ("jordan_buyer", "Hey, is the iPhone XR unlocked for all carriers?"),
        ("kofi_seller", "Yes, fully unlocked. Battery health is 89 percent."),
        ("kofi_seller", "Easier to text me, zero four one two three four five six seven eight"),
        ("jordan_buyer", "I'd rather keep it here in the app so I'm covered by buyer protection."),
    ]),
]


def request(method, path, user, body=None, files=None):
    url = f"{BASE}{path}?api_key={API_KEY}"
    headers = {"Authorization": TOKENS[user], "stream-auth-type": "jwt"}
    data = None
    if files:
        boundary = uuid.uuid4().hex
        name, payload = files
        mime = mimetypes.guess_type(name)[0] or "image/jpeg"
        data = (f"--{boundary}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"{name}\"\r\n"
                f"Content-Type: {mime}\r\n\r\n").encode() + payload + f"\r\n--{boundary}--\r\n".encode()
        headers["Content-Type"] = f"multipart/form-data; boundary={boundary}"
    elif body is not None:
        data = json.dumps(body).encode()
        headers["Content-Type"] = "application/json"
    req = urllib.request.Request(url, data=data, method=method, headers=headers)
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.load(r)


def describe(message):
    action = (message.get("moderation") or {}).get("action", "none")
    return f"type={message.get('type')} moderation={action} text={message.get('text', '')[:70]!r}"


def seed_listings():
    images = {}
    for listing_id, seller, photo, title, price, category, condition, description in LISTINGS:
        path = f"TestAssets/listings/{photo}"
        upload = request("POST", "/channels/marketplace/listings/image", seller,
                         files=(photo, open(path, "rb").read()))
        images[listing_id] = upload["file"]
        message = {
            "id": f"listing-{listing_id}",
            "text": f"{title}\n\n{description}",
            "attachments": [{"type": "image", "image_url": upload["file"], "fallback": photo}],
            "listing_price": price,
            "listing_currency": "USD",
            "listing_category": category,
            "listing_condition": condition,
            "listing_location": LOCATIONS[seller],
        }
        result = request("POST", "/channels/marketplace/listings/message", seller, {"message": message})
        print("listing", listing_id, describe(result["message"]))
        time.sleep(0.4)
    return images


def seed_conversations(images):
    listings = {l[0]: l for l in LISTINGS}
    for listing_id, buyer, lines in CONVERSATIONS:
        _, seller, _, title, price, *_ = listings[listing_id]
        channel_id = f"deal-{listing_id}-{buyer}"
        request("POST", f"/channels/messaging/{channel_id}/query", buyer, {
            "data": {
                "members": [buyer, seller],
                "name": title,
                "image": images[listing_id],
                "listing_message_id": f"listing-{listing_id}",
                "listing_price": price,
                "listing_seller_id": seller,
            },
            "state": False,
        })
        for user, text in lines:
            result = request("POST", f"/channels/messaging/{channel_id}/message", user, {"message": {"text": text}})
            print(" ", channel_id, user, describe(result["message"]))
            time.sleep(0.4)


if __name__ == "__main__":
    seed_conversations(seed_listings())
