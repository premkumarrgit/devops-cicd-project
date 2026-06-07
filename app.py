from flask import Flask, render_template_string

app = Flask(__name__)

@app.route('/')
def home():
    return render_template_string('''
    <!DOCTYPE html>
    <html>
    <head>
        <title>DevOps App</title>
        <style>
            body { font-family: Arial; text-align: center; padding: 50px; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; }
            h1 { font-size: 3em; }
            p { font-size: 1.5em; }
        </style>
    </head>
    <body>
        <h1>🚀 DevOps CI/CD Pipeline</h1>
        <p>Application deployed successfully!</p>
        <p>Jenkins → Docker → Kubernetes</p>
    </body>
    </html>
    ''')

@app.route('/health')
def health():
    return {'status': 'healthy'}, 200

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
