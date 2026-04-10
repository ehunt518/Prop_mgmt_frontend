# --- Stage 1: Build the Vue App ---
# We use a Node environment just to compile the code
FROM node:20-alpine as build-stage
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
# This compiles your Vue code into plain HTML/JS/CSS
RUN npm run build 

# --- Stage 2: Serve the App ---
# We use Nginx to serve the compiled files to the internet
FROM nginx:stable-alpine as production-stage
COPY --from=build-stage /app/dist /usr/share/nginx/html

# Nginx serves on port 80 by default
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]