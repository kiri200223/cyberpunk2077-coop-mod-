package main

import (
	"bufio"
	"bytes"
	"encoding/json"
	"io"
	"log"
	"net"
	"sync"
	"time"
)

const (
	listenAddr = "0.0.0.0:2077"
	maxClients = 4
)

type Client struct {
	conn net.Conn
	addr string
	mu   sync.Mutex
}

func (c *Client) Send(data []byte) error {
	c.mu.Lock()
	defer c.mu.Unlock()
	_, err := c.conn.Write(data)
	return err
}

type Server struct {
	mu      sync.RWMutex
	clients map[*Client]struct{}
}

func NewServer() *Server {
	return &Server{
		clients: make(map[*Client]struct{}),
	}
}

func (s *Server) AddClient(c *Client) (int, bool) {
	s.mu.Lock()
	defer s.mu.Unlock()
	if len(s.clients) >= maxClients {
		return len(s.clients), false
	}
	s.clients[c] = struct{}{}
	return len(s.clients), true
}

func (s *Server) RemoveClient(c *Client) int {
	s.mu.Lock()
	defer s.mu.Unlock()
	if _, exists := s.clients[c]; exists {
		delete(s.clients, c)
		_ = c.conn.Close()
	}
	return len(s.clients)
}

func (s *Server) Broadcast(sender *Client, payload []byte) {
	echoToSelf := bytes.Contains(payload, []byte(`"echo":true`))

	s.mu.RLock()
	peers := make([]*Client, 0, len(s.clients))
	for peer := range s.clients {
		if peer != sender || echoToSelf {
			peers = append(peers, peer)
		}
	}
	s.mu.RUnlock()

	for _, peer := range peers {
		if err := peer.Send(payload); err != nil {
			log.Printf("[!] Ошибка отправки клиенту %s: %v", peer.addr, err)
			s.RemoveClient(peer)
		}
	}
}

func (s *Server) HandleConnection(conn net.Conn) {
	if tcpConn, ok := conn.(*net.TCPConn); ok {
		_ = tcpConn.SetKeepAlive(true)
		_ = tcpConn.SetKeepAlivePeriod(15 * time.Second)
		_ = tcpConn.SetNoDelay(true)
	}

	client := &Client{
		conn: conn,
		addr: conn.RemoteAddr().String(),
	}

	count, ok := s.AddClient(client)
	if !ok {
		log.Printf("[!] Лимит игроков (%d) достигнут, отклоняем %s", maxClients, client.addr)
		_ = conn.Close()
		return
	}
	log.Printf("[+] Подключился: %s (онлайн: %d)", client.addr, count)

	defer func() {
		left := s.RemoveClient(client)
		log.Printf("[-] Отключился: %s (онлайн: %d)", client.addr, left)
	}()

	reader := bufio.NewReaderSize(conn, 64*1024)
	for {
		line, err := reader.ReadBytes('\n')
		if err != nil {
			if err != io.EOF {
				log.Printf("[!] Ошибка чтения от %s: %v", client.addr, err)
			}
			return
		}

		trimmed := bytes.TrimSpace(line)
		if len(trimmed) == 0 {
			continue
		}

		if !json.Valid(trimmed) {
			continue
		}

		out := make([]byte, 0, len(trimmed)+2)
		out = append(out, trimmed...)
		out = append(out, '\r', '\n')

		s.Broadcast(client, out)
	}
}

func main() {
	ln, err := net.Listen("tcp", listenAddr)
	if err != nil {
		log.Fatalf("[!] Не удалось запустить сервер на %s: %v", listenAddr, err)
	}
	defer ln.Close()

	log.Printf("[*] CyberCoop Go Server запущен на %s", listenAddr)
	srv := NewServer()

	for {
		conn, err := ln.Accept()
		if err != nil {
			log.Printf("[!] Ошибка Accept: %v", err)
			continue
		}
		go srv.HandleConnection(conn)
	}
}