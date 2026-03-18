# 🛜 Local Dev Server Manager

A lightweight PowerShell tool that lets you expose your local development server to your LAN instantly — **no ngrok required**.

> Think of it as a minimal, local-first alternative to ngrok for testing on devices in the same network.

---

## ✨ Features

- 🔓 Open any TCP port in Windows Firewall instantly
- 🌐 Automatically detects your local IP addresses
- 📱 Generates QR codes for quick mobile access
- 🔄 Automatically switches Network Profile (Public → Private)
- ♻️ Restores original network settings on exit
- 🧹 Cleans up firewall rules automatically
- ⚡ No dependencies (uses built-in Windows tools)

---

## 🆚 Why not ngrok?

| Feature            | This Tool              | ngrok                |
|------------------|----------------------|----------------------|
| Internet requirement   | ❌ (LAN only)        | ✅                   |
| Setup             | ✅ Zero setup        | ❌ Requires an account        |
| Speed             | ⚡ Very fast (local) | 🌐 Depends on tunnel |
| Privacy           | 🔒 Fully local     | ❌ Through external server   |

👉 Use this tool when you just need to test your app on:
- Your phone
- Another PC in the same Wi-Fi
- Local devices

---

## 📦 Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/local-dev-server-manager.git
cd local-dev-server-manager
```

2. Run the script (as Administrator):
```powershell
powershell -ExecutionPolicy Bypass -File devtool.ps1
```
or just open with double-click

---

## 🛠 Usage

### Open a port
```bash
open <PORT>   //for example, "open 3000"
```

This will:
- Open the firewall port
- Show your local URLs
- Generate QR codes for mobile access

### Exit
```bash
exit
```

This will:
- Remove firewall rules
- Restore network profile

---

## 📱 Example Output

```
Wi-Fi: http://192.168.1.42:3000
[ QR CODE HERE ]
```

Scan the QR code from your phone and access your app instantly.
![screenshot](https://github.com/user-attachments/assets/077b2962-48fd-49de-b10e-ad065d075a4b)


---

## ⚠️ Requirements

- Windows 10 / 11
- PowerShell
- Administrator privileges

---

## 🔒 Security Notes

- Only opens ports temporarily
- Only affects local network (LAN)
- Automatically restores settings on exit

---

## 🧠 How it works

- Detects active network interfaces
- Temporarily switches network profile to **Private**
- Opens firewall rules for selected ports
- Generates access URLs + QR codes
- Cleans everything up on exit


---

## 🤝 Contributing

Pull requests are welcome. Feel free to open issues or suggest improvements.

---

## 📄 License

MIT License

---

## ⭐ Support

If you find this useful, consider giving the repo a star ⭐

