# Use the standard Node environment
FROM node:20-alpine
WORKDIR /app

# Install all dependencies exactly as they are on your local machine
COPY package.json ./
RUN npm install

# Copy your source code and build the Vue application
COPY . .
RUN npm run build

# Tell Docker to expose the port Cloud Run expects
EXPOSE 8080

# Boot Vite's built-in production server
# --host 0.0.0.0 forces it to expose the network to Cloud Run
# --port 8080 aligns perfectly with Cloud Run's expectations
CMD ["npm", "run", "preview", "--", "--host", "0.0.0.0", "--port", "8080"]