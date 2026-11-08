#include <bits/stdc++.h>
using namespace std;
int main() {
    int n, m;
    cin >> n >> m;
    vector<vector<pair<int, int>>> adj(n);
    for (int i = 0; i < m; i++) {
        int u, v, w;
        cin >> u >> v >> w;
        adj[u].push_back({v, w});
        adj[v].push_back({u, w}); }
    int k;
    cin >> k;
    set<pair<int, int>> restricted;
    for (int i = 0; i < k; i++) {
        int u, v;
        cin >> u >> v;
        restricted.insert({u, v});
        restricted.insert({v, u}); }
    int src, dest;
    cin >> src >> dest;
    const long long INF = LLONG_MAX;
    vector<long long> dist(n, INF);
    vector<int> parent(n, -1);
    priority_queue<pair<long long, int>,
                   vector<pair<long long, int>>,
                   greater<pair<long long, int>>> pq;
    dist[src] = 0;
    pq.push({0, src});
    while (!pq.empty()) {
        auto [d, u] = pq.top();
        pq.pop();
        if (d != dist[u])
            continue;
        for (auto [v, w] : adj[u]) {
            if (restricted.count({u, v}))
                continue;
            if (dist[v] > d + w) {
                dist[v] = d + w;
                parent[v] = u;
                pq.push({dist[v], v}); }} }
    if (dist[dest] == INF) {
        cout << "No valid path exists\n";
        return 0; }
    cout << "Shortest distance: " << dist[dest] << "\n";
    vector<int> path;
    for (int v = dest; v != -1; v = parent[v])
        path.push_back(v);
    reverse(path.begin(), path.end());
    cout << "Path: ";
    for (int v : path)
        cout << v << " ";
    return 0;
}