//
//  SoundEngine.swift
//  SwiftMicroInteractions
//
//  Created by DAWNCR0W on 2025-07-10.
//

import AVFoundation
import UIKit

/// Engine responsible for playing sound feedback
public final class SoundEngine {
    
    /// Shared instance of the sound engine
    public static let shared = SoundEngine()
    
    /// Cache for preloaded audio players
    private var audioPlayers: [String: AVAudioPlayer] = [:]
    
    /// Sound file extension
    private let soundFileExtension = "caf"
    
    /// Queue for sound operations
    private let soundQueue = DispatchQueue(label: "com.swiftmicrointeractions.soundengine", attributes: .concurrent)
    
    private init() {
        setupAudioSession()
        preloadSounds()
    }
    
    /// Setup audio session for optimal playback
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    /// Preload common sounds to minimize latency
    private func preloadSounds() {
        let commonSounds: [SoundStyle] = [.tap, .click, .pop, .success, .failure, .warning]
        
        for sound in commonSounds {
            _ = loadSound(named: sound.fileName)
        }
    }
    
    /// Load a sound file and return the audio player
    private func loadSound(named name: String) -> AVAudioPlayer? {
        // Check cache first
        if let cachedPlayer = audioPlayers[name] {
            return cachedPlayer
        }
        
        // Try to load from bundle - supporting both SPM and other integration methods
        var url: URL? = nil
        
        // First try Bundle.module for SPM
        #if SWIFT_PACKAGE
        url = Bundle.module.url(forResource: name, withExtension: soundFileExtension)
        #endif
        
        // If not found or not using SPM, try the bundle of this class
        if url == nil {
            url = Bundle(for: type(of: self)).url(forResource: name, withExtension: soundFileExtension)
        }
        
        // If still not found, try main bundle
        if url == nil {
            url = Bundle.main.url(forResource: name, withExtension: soundFileExtension)
        }
        
        guard let soundURL = url else {
            // Try system sounds as fallback
            return loadSystemSound(for: name)
        }
        
        do {
            let player = try AVAudioPlayer(contentsOf: soundURL)
            player.prepareToPlay()
            
            // Cache the player
            soundQueue.async(flags: .barrier) {
                self.audioPlayers[name] = player
            }
            
            return player
        } catch {
            print("Failed to load sound \(name): \(error)")
            return nil
        }
    }
    
    /// Load system sound as fallback
    private func loadSystemSound(for name: String) -> AVAudioPlayer? {
        // This method now just returns nil to indicate system sound should be used
        return nil
    }
    
    /// Play system sound directly
    private func playSystemSound(for name: String) {
        // Map to system sound IDs
        let systemSoundID: SystemSoundID
        
        switch name {
        case "tap", "click":
            systemSoundID = 1104 // Keyboard tap
        case "pop":
            systemSoundID = 1306 // SMS received
        case "success":
            systemSoundID = 1111 // Begin recording
        case "error", "failure":
            systemSoundID = 1053 // SMS sent
        case "warning":
            systemSoundID = 1106 // Keyboard delete
        case "whoosh":
            systemSoundID = 1303 // Mail sent
        default:
            systemSoundID = 1104 // Default to tap
        }
        
        // Play system sound directly
        if MicroInteractionConfig.shared.soundVolume > 0 {
            AudioServicesPlaySystemSound(systemSoundID)
        }
    }
    
    /// Play sound for the given style
    public func play(_ style: SoundStyle) {
        guard MicroInteractionConfig.shared.isSoundEnabled else { return }
        
        soundQueue.async {
            if let player = self.loadSound(named: style.fileName) {
                // Create a copy for concurrent playback
                if let data = player.data {
                    do {
                        let newPlayer = try AVAudioPlayer(data: data)
                        newPlayer.volume = MicroInteractionConfig.shared.soundVolume
                        newPlayer.prepareToPlay()
                        newPlayer.play()
                    } catch {
                        // Fallback to shared player
                        player.volume = MicroInteractionConfig.shared.soundVolume
                        player.play()
                    }
                } else {
                    player.volume = MicroInteractionConfig.shared.soundVolume
                    player.play()
                }
            } else {
                // No custom sound file found, use system sound
                DispatchQueue.main.async {
                    self.playSystemSound(for: style.fileName)
                }
            }
        }
    }
    
    /// Preload a custom sound file
    public func preloadCustomSound(fileName: String) {
        soundQueue.async {
            _ = self.loadSound(named: fileName)
        }
    }
    
    /// Clear sound cache to free memory
    public func clearCache() {
        soundQueue.async(flags: .barrier) {
            self.audioPlayers.removeAll()
        }
    }
}
