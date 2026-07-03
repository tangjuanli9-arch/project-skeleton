/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  transpilePackages: ["@{{PROJECT_SLUG}}/core", "@{{PROJECT_SLUG}}/ui", "@{{PROJECT_SLUG}}/api-client"],
};

export default nextConfig;
