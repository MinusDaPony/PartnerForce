Partner_Force = SMODS.current_mod

SMODS.current_mod.optional_features = function()
    return {
        quantum_enhancements = true
    }
end

SMODS.Atlas{
    key = "partforce_partners",
    px = 46,
    py = 58,
    path = "Partners.png"
}

Partner_API.Partner{
    key = "write_off",
    name = "Write-off Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 5, y = 1},
    config = {
        extra = {
            bankrupt_at = 10
        }
    },
    link_config = {j_credit_card = 1, j_fuseforce_rewards_card = 1},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    if link_level then key = key.."_"..link_level end
        return {
            key = key,
            vars = {
            card.ability.extra.bankrupt_at,
            }
        }
    end,
    calculate = function(self, card, context)
        if context.setting_blind then
            local link_level = self:get_link_level()
            if link_level and G.GAME.dollars < 0 then
                G.GAME.dollar_buffer = (G.GAME.dollar_buffer or 0) + 1 + (math.floor((G.GAME.dollars+1) / -5))
                return {
                    dollars = 1 + (math.floor((G.GAME.dollars+1) / -5)),
                    func = function() -- This is for timing purposes, it runs after the dollar manipulation
                        G.E_MANAGER:add_event(Event({
                            func = function()
                                G.GAME.dollar_buffer = 0
                                return true
                            end
                        }))
                    end
                }
            end
        end        
    end,
    calculate_begin = function(self, card)
        if G.jokers then
            G.GAME.bankrupt_at = G.GAME.bankrupt_at - card.ability.extra.bankrupt_at
        end
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_credit_card" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end,
}

Partner_API.Partner{
    key = "sacrifice",
    name = "Sacrifice Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 5, y = 5},
    config = {
        extra = {
            x_mult_mod = 0.2,
            x_mult = 1,
            x_mult_kill = 0.5,
            active = 1,
            voucher = 0
        }
    },
    link_config = {j_ceremonial = 1, j_fuseforce_extortion = 2, j_fuseforce_serial_killer = 3, j_fuseforce_gold_serial_killer = 3},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    if link_level then key = key.."_"..link_level end
    if link_level == 3 and card.ability.extra.active == 0 then
        card.config.center.pos = {x = 2, y = 17}
        card:set_sprites(card.config.center)
    elseif link_level == 3 and card.ability.extra.active == 1 then
        card.config.center.pos = {x = 1, y = 17}
        card:set_sprites(card.config.center)
    elseif link_level == 2 and card.ability.extra.active == 0 then
        card.config.center.pos = {x = 8, y = 18}
        card:set_sprites(card.config.center)
    elseif link_level == 2 and card.ability.extra.active == 1 then
        card.config.center.pos = {x = 5, y = 5}
        card:set_sprites(card.config.center)
    elseif card.ability.extra.active == 0 then
        card.config.center.pos = {x = 8, y = 18}
        card:set_sprites(card.config.center)
    elseif G.GAME.selected_partner then
        card.config.center.pos = {x = 5, y = 5}
        card:set_sprites(card.config.center)
    end
        return {
            key = key,
            vars = {
            card.ability.extra.x_mult_mod,
            card.ability.extra.x_mult,
            card.ability.extra.x_mult_kill,
            card.ability.extra.voucher
            }
        }
    end,
    calculate = function(self, card, context)
        if context.partner_click then
            local link_level = self:get_link_level()
            if link_level == 3 and card.ability.extra.active == 1 then
                card.ability.extra.active = 0
                card:juice_up(1, 1)
                card.config.center.pos = {x = 2, y = 17}
                card:set_sprites(card.config.center)
            elseif link_level and card.ability.extra.active == 1 then
                card.ability.extra.active = 0
                card:juice_up(1, 1)
                card.config.center.pos = {x = 8, y = 18}
                card:set_sprites(card.config.center)
            elseif link_level == 3 and card.ability.extra.active == 0 then
                card.ability.extra.active = 1
                card:juice_up(1, 1)
                card.config.center.pos = {x = 1, y = 17}
                card:set_sprites(card.config.center)
            elseif card.ability.extra.active == 0 then
                card.ability.extra.active = 1
                card:juice_up(1, 1)
                card.config.center.pos = {x = 5, y = 5}
                card:set_sprites(card.config.center)
            end
        end
        if context.setting_blind then
            local sliced_card = nil
            local link_level = self:get_link_level()
            if (card.ability.extra.active == 1 or not link_level) and #G.jokers.cards >= G.jokers.config.card_limit then
                sliced_card = G.jokers.cards[#G.jokers.cards]
            end
            if sliced_card and not sliced_card.getting_sliced and not SMODS.is_eternal(sliced_card, card) then
                sliced_card.getting_sliced = true
                G.GAME.joker_buffer = (G.GAME.joker_buffer or 0) - 1
                G.E_MANAGER:add_event(Event({
                    func = function()
                        G.GAME.joker_buffer = 0
                        card.ability.extra.x_mult = card.ability.extra.x_mult + card.ability.extra.x_mult_mod
                        card:juice_up(0.8, 0.8)
                        sliced_card:start_dissolve({ HEX("57ecab") }, nil, 1.6)
                        play_sound('slice1', 0.96 + math.random() * 0.08)
                        return true
                    end
                }))
                return {
                    message = localize { type = 'variable', key = 'a_xmult', vars = { card.ability.extra.x_mult + card.ability.extra.x_mult_mod } },
                    colour = G.C.RED,
                    no_juice = true
                }
            elseif sliced_card and not sliced_card.getting_sliced and SMODS.is_eternal(sliced_card, card) then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        card:juice_up(0.8, 0.8)
                        play_sound('slice1', 0.96 + math.random() * 0.08)
                        return true
                    end
                }))
                G.E_MANAGER:add_event(Event({
                    trigger = "after",
                    delay = 1,
                    func = function()
                        play_sound('cancel', 0.90)
                        sliced_card:juice_up(0.8, 0.8)
                        return true
                    end
                }))
                return {
                    message = localize ('k_nope_ex'),
                    colour = G.C.RED,
                    no_juice = true
                }
            end
        end
        if context.joker_main and card.ability.extra.x_mult > 1 then
            return {
                x_mult = card.ability.extra.x_mult
            }
        end
--        for i = 1, #G.jokers.cards do
--            if G.jokers.cards[i].getting_sliced then
--                local link_level = self:get_link_level()
--                if link_level == 3 then
--                    card.ability.extra.x_mult = card.ability.extra.x_mult + card.ability.extra.x_mult_kill
--                end
--            end
--        end
        if context.joker_type_destroyed then
            local link_level = self:get_link_level()
            if link_level == 3 then
                card.ability.extra.x_mult = card.ability.extra.x_mult + card.ability.extra.x_mult_kill
            end
        end
        if context.card_added or context.starting_shop or context.joker_main then
            local link_level = self:get_link_level()
            if (link_level == 2 or next(SMODS.find_card('j_fuseforce_extortion'))) and card.ability.extra.voucher == 0 then
                card.ability.extra.voucher = 1
                SMODS.change_voucher_limit(1)
            elseif not (link_level == 2 or next(SMODS.find_card('j_fuseforce_extortion'))) and card.ability.extra.voucher == 1 then
                card.ability.extra.voucher = 0
                SMODS.change_voucher_limit(-1)
            end
            if link_level == 3 and next(SMODS.find_card('j_fuseforce_serial_killer')) then
                for i = 1, #G.jokers.cards do
                    if G.jokers.cards[i].config.center.key == 'j_fuseforce_serial_killer' then
                        if G.jokers.cards[i].ability.eternal ~= true then
                            G.jokers.cards[i].ability.eternal = true
                        end
                        if not G.jokers.cards[i].edition or not G.jokers.cards[i].edition.key == "e_negative" then
                        G.jokers.cards[i]:set_edition( 'e_negative' )
                        end
                    end
                end
            end
        end
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_ceremonial" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end
}

Partner_API.Partner{
    key = "go",
    name = "Go! Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 1, y = 2},
    config = {
        extra = {
            mult = 5,
            hand_size = 1,
            chips = 0,
            chips_mod = 10
        }
    },
    link_config = {j_banner = 1, j_fuseforce_colour_guard = 2, j_fuse_flag_bearer = 3},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    if link_level == 2 or link_level == 3 then key = key.."_"..link_level end
    if link_level == 3 then
        card.config.center.pos = {x = 2, y = 19}
        card:set_sprites(card.config.center)
    elseif link_level == 2 then
        card.config.center.pos = {x = 0, y = 19}
        card:set_sprites(card.config.center)
    elseif G.GAME.selected_partner then
        card.config.center.pos = {x = 1, y = 2}
        card:set_sprites(card.config.center)
    end
        return {
            key = key,
            vars = {
            link_level and (card.ability.extra.mult * 2) or card.ability.extra.mult,
            (link_level and (card.ability.extra.mult * 2) or card.ability.extra.mult) * G.GAME.current_round.discards_left,
            card.ability.extra.hand_size,
            card.ability.extra.chips,
            card.ability.extra.chips_mod
            }
        }
    end,
    calculate = function(self, card, context)
        if context.initial_scoring_step then
            local link_level = self:get_link_level()
            if link_level then
                return {
                    mult = card.ability.extra.mult * 2 * G.GAME.current_round.discards_left
                }
            else
                return {
                    mult = card.ability.extra.mult * G.GAME.current_round.discards_left
                }
            end
        end
        if context.setting_blind then
            local link_level = self:get_link_level()
            if (link_level == 2 or next(SMODS.find_card('j_fuseforce_colour_guard'))) then
                G.E_MANAGER:add_event(Event({func = function()
                    G.hand:change_size(card.ability.extra.hand_size)
                    G.GAME.round_resets.temp_handsize = (G.GAME.round_resets.temp_handsize or 0) + card.ability.extra.hand_size
                    card_eval_status_text(card, "extra", nil, nil, nil, {message = localize{type = "variable", key = "a_handsize", vars = {card.ability.extra.hand_size}}})
                return true end}))
            end
        end
        if context.before then
            local link_level = self:get_link_level()
            if link_level == 3 then
                card.ability.extra.chips = card.ability.extra.chips + card.ability.extra.chips_mod
            end
        end
        if context.discard and context.other_card == context.full_hand[#context.full_hand] then
            local link_level = self:get_link_level()
            local prev_chips = card.ability.extra.chips
            card.ability.extra.chips = math.max(0, card.ability.extra.chips - card.ability.extra.chips_mod)
            if card.ability.extra.chips ~= prev_chips then
                card_eval_status_text(card, "extra", nil, nil, nil,
                {message = localize { type = 'variable', key = 'a_chips_minus', vars = { card.ability.extra.chips_mod } },
                colour = G.C.CHIPS})
            end
        end
        if context.joker_main and card.ability.extra.chips > 0 then
            return {
                chips = card.ability.extra.chips
            }
        end
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_banner" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end
}

Partner_API.Partner{
    key = "sculpt",
    name = "Sculpt Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 3, y = 2},
    config = {
        extra = {
            mult = 4
        }
    },
    link_config = {j_marble = 1, j_fuseforce_miner = 2, j_fuseforce_ivy = 3, j_fuseforce_moorstone = 4},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    if link_level then key = key.."_"..link_level end
    if link_level == 4 then
        card.config.center.pos = {x = 5, y = 19}
        card:set_sprites(card.config.center)
    elseif link_level == 3 then
        card.config.center.pos = {x = 4, y = 19}
        card:set_sprites(card.config.center)
    elseif link_level == 2 then
        card.config.center.pos = {x = 3, y = 19}
        card:set_sprites(card.config.center)
    elseif G.GAME.selected_partner then
        card.config.center.pos = {x = 3, y = 2}
        card:set_sprites(card.config.center)
    end
        return {
            key = key,
            vars = {
            card.ability.extra.mult
            }
        }
    end,
    calculate = function(self, card, context)
        if context.setting_blind then
            local link_level = self:get_link_level()
            if link_level then
                local valid_cards = {}
                local stone_card = nil
                local stone_card2 = nil
                for _, playing_card in ipairs(G.playing_cards) do
                    if not next(SMODS.get_enhancements(playing_card)) then
                        valid_cards[#valid_cards + 1] = playing_card
                    end
                end
                if valid_cards then
                    stone_card = pseudorandom_element(valid_cards, 'marble')
                    stone_card2 = pseudorandom_element(valid_cards, 'stone')
                end
                if stone_card then
                    stone_card:set_ability('m_stone')
                end
                if stone_card2 and (link_level == 3 or next(SMODS.find_card('j_fuseforce_ivy'))) then
                    stone_card2:set_ability('m_wild')
                elseif stone_card2 and (link_level == 2 or next(SMODS.find_card('j_fuseforce_miner'))) then
                    stone_card2:set_ability('m_gold')
                end
            end
            if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit - 2 and (next(SMODS.find_card('j_fuseforce_miner'))) and (link_level == 3 or next(SMODS.find_card('j_fuseforce_ivy'))) then
                G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 3
                return {
                    message = localize('k_plus_tarot'),
                    message_card = card,
                    func = function() -- This is for timing purposes, everything here runs after the message
                        G.E_MANAGER:add_event(Event({
                            func = (function()
                                SMODS.add_card {
                                    area = G.consumeables,
                                    set = 'Tarot',
                                    key = 'c_tower',
                                    key_append = 'build' -- Optional, useful for manipulating the random seed and checking the source of the creation in `in_pool`.
                                }
                                SMODS.add_card {
                                    area = G.consumeables,
                                    set = 'Tarot',
                                    key = 'c_lovers',
                                    key_append = 'build' -- Optional, useful for manipulating the random seed and checking the source of the creation in `in_pool`.
                                }
                                SMODS.add_card {
                                    area = G.consumeables,
                                    set = 'Tarot',
                                    key = 'c_devil',
                                    key_append = 'build' -- Optional, useful for manipulating the random seed and checking the source of the creation in `in_pool`.
                                }
                                G.GAME.consumeable_buffer = 0
                                return true
                            end)
                        }))
                    end
                }
            elseif #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit - 1 and ((link_level == 2 or next(SMODS.find_card('j_fuseforce_miner'))) or (link_level == 3 or next(SMODS.find_card('j_fuseforce_ivy')))) then
                G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 2
                local fusekey = 'c_devil'
                if (link_level == 3 or next(SMODS.find_card('j_fuseforce_ivy'))) then
                    fusekey = 'c_lovers'
                end
                return {
                    message = localize('k_plus_tarot'),
                    message_card = card,
                    func = function() -- This is for timing purposes, everything here runs after the message
                        G.E_MANAGER:add_event(Event({
                            func = (function()
                                SMODS.add_card {
                                    area = G.consumeables,
                                    set = 'Tarot',
                                    key = 'c_tower',
                                    key_append = 'build' -- Optional, useful for manipulating the random seed and checking the source of the creation in `in_pool`.
                                }
                                SMODS.add_card {
                                    area = G.consumeables,
                                    set = 'Tarot',
                                    key = fusekey,
                                    key_append = 'build' -- Optional, useful for manipulating the random seed and checking the source of the creation in `in_pool`.
                                }
                                G.GAME.consumeable_buffer = 0
                                return true
                            end)
                        }))
                    end
                }
            elseif #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                return {
                    message = localize('k_plus_tarot'),
                    message_card = card,
                    func = function() -- This is for timing purposes, everything here runs after the message
                        G.E_MANAGER:add_event(Event({
                            func = (function()
                                SMODS.add_card {
                                    area = G.consumeables,
                                    set = 'Tarot',
                                    key = 'c_tower',
                                    key_append = 'build' -- Optional, useful for manipulating the random seed and checking the source of the creation in `in_pool`.
                                }
                                G.GAME.consumeable_buffer = 0
                                return true
                            end)
                        }))
                    end
                }
            end
        end
        if context.individual and context.cardarea == G.play and (context.other_card.ability.effect == 'Stone Card' or SMODS.has_enhancement(context.other_card, 'm_stone')) then
            local link_level = self:get_link_level()
            if link_level == 4 then
                return {
                    mult = card.ability.extra.mult
                }
            end
        end     
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_marble" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end
}

Partner_API.Partner{
    key = "noclip",
    name = "Noclip Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 6, y = 2},
    config = {
        extra = {
            stored = 0,
            stored_key = nil,
            stored_type = nil,
            xchips = 0.1,
            fusions = 0
        }
    },
    link_config = {j_misprint = 1, j_fuseforce_horizontal = 2, j_fuseforce_fused = 3},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    local suit = G.deck and G.deck.cards[1] and G.deck.cards[#G.deck.cards].base.suit or 'Spades'
    if link_level then key = key.."_"..link_level end
    if link_level == 3 then
        card.config.center.pos = {x = 7, y = 17}
        card:set_sprites(card.config.center)
    elseif link_level == 2 then
        card.config.center.pos = {x = 6, y = 18}
        card:set_sprites(card.config.center)
    elseif G.GAME.selected_partner then
        card.config.center.pos = {x = 6, y = 2}
        card:set_sprites(card.config.center)
    end
    if G.jokers.cards then
        card.ability.extra.fusions = 0
        for _, owned in ipairs(G.jokers.cards) do
            if (owned.config.center.config.rarity == 5
            or owned.config.center.rarity == "fuse_fusion"
            or owned.config.center.rarity == "fuseforce_leg_fusion"
            or owned.config.center.rarity == "tsun_leg_fusion"
            or owned.config.center.rarity == "tsun_gold_legendary"
            or owned.config.center.rarity == "fuseforce_gold_fusion"
            or owned.config.center.rarity == "tsun_gold_fusion") then
                card.ability.extra.fusions = card.ability.extra.fusions + 1
            end
        end
    end
        return {
            key = key,
            vars = {
            G.deck and G.deck.cards[1] and G.deck.cards[#G.deck.cards].base.id or 11,
            1 + ((G.deck and G.deck.cards[1] and G.deck.cards[#G.deck.cards].base.id or 11) /20),
            card.ability.extra.xchips,
            1 + (card.ability.extra.xchips * card.ability.extra.fusions),
            G.deck and localize(G.deck.cards[#G.deck.cards].base.value, 'ranks') or 'Jack',
            --localize((G.deck.cards[#G.deck.cards] or {}).rank or 'Jack', 'ranks'),
            colours = { G.C.SUITS[suit] }
            }
        }
    end,
    calculate = function(self, card, context)
        if context.partner_click and G.jokers and #G.jokers.highlighted == 1 then
            local joker = G.jokers.highlighted[1]
            local link_level = self:get_link_level()
            if card.ability.extra.stored == 0 and joker.edition and (link_level == 2 or next(SMODS.find_card('j_fuseforce_horizontal'))) then
                card.ability.extra.stored_key = joker.edition.key
                card.ability.extra.stored_type = joker.edition.type
                joker:set_edition({ false })
                card.ability.extra.stored = 1
            elseif card.ability.extra.stored == 1 and not joker.edition then
                joker:set_edition({ type = card.ability.extra.stored_type })
                card.ability.extra.stored = 0
                card.ability.extra.stored_key = nil
                card.ability.extra.stored_type = nil
            end
        end
        if context.before then
            local link_level = self:get_link_level()
            card.ability.extra.fusions = 0
            for _, owned in ipairs(G.jokers.cards) do
                if (owned.config.center.config.rarity == 5
                or owned.config.center.rarity == "fuse_fusion"
                or owned.config.center.rarity == "fuseforce_leg_fusion"
                or owned.config.center.rarity == "tsun_leg_fusion"
                or owned.config.center.rarity == "tsun_gold_legendary"
                or owned.config.center.rarity == "fuseforce_gold_fusion"
                or owned.config.center.rarity == "tsun_gold_fusion") then
                    card.ability.extra.fusions = card.ability.extra.fusions + 1
                end
            end
        end
        if context.joker_main then
            local link_level = self:get_link_level()
            if link_level == 3 then
                return {
                    xchips = 1 + (card.ability.extra.xchips * card.ability.extra.fusions),
                    xmult = 1 + ((G.deck and G.deck.cards[1] and G.deck.cards[#G.deck.cards].base.id or 11) /20)
                }
            elseif link_level then
                return {
                    xmult = 1 + ((G.deck and G.deck.cards[1] and G.deck.cards[#G.deck.cards].base.id or 11) /20)
                }
            else
                return {
                    mult = G.deck and G.deck.cards[1] and G.deck.cards[#G.deck.cards].base.id or 11
                }
            end
        end
    end,
    draw = function(self, card, layer)
        if card.ability.extra.stored == 1 and card.ability.extra.stored_type ~= nil then
            card.children.center:draw_shader(card.ability.extra.stored_type, nil, card.ARGS.send_to_shader)
        end
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_misprint" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end
}

Partner_API.Partner{
    key = "exhaust",
    name = "Exhaust Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 4, y = 7},
    config = {
        extra = {
            cost = 1,
            selection_size = 1,
            limit = 1,
            amount = 0
        }
    },
    link_config = {j_dusk = 1, j_fuse_camping_trip = 2, j_fuseforce_high_noon = 2},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    if link_level then key = key.."_1" end
        return {
            key = key,
            vars = {
            card.ability.extra.cost,
            link_level == 2 and link_level or card.ability.extra.selection_size
            }
        }
    end,
    calculate = function(self, card, context)
        if context.partner_click and G.STATE == G.STATES.SELECTING_HAND and G.GAME.current_round.hands_left > 1 then
            local link_level = self:get_link_level()
            if link_level == 2 then
                ease_hands_played(-card.ability.extra.cost)
                G.hand.config.highlighted_limit = G.hand.config.highlighted_limit + (card.ability.extra.selection_size * 2)
                card.ability.extra.amount = card.ability.extra.amount + 2
                if SMODS.change_play_limit and SMODS.change_discard_limit then
                    SMODS.change_play_limit(2)
                    SMODS.change_discard_limit(2)
                end
                return true
            elseif link_level == 1 then
                ease_hands_played(-card.ability.extra.cost)
                G.hand.config.highlighted_limit = G.hand.config.highlighted_limit + card.ability.extra.selection_size
                card.ability.extra.amount = card.ability.extra.amount + 1
                if SMODS.change_play_limit and SMODS.change_discard_limit then
                    SMODS.change_play_limit(1)
                    SMODS.change_discard_limit(1)
                end
                return true
            elseif not link_level and card.ability.extra.limit == 1 then
                ease_hands_played(-card.ability.extra.cost)
                G.hand.config.highlighted_limit = G.hand.config.highlighted_limit + card.ability.extra.selection_size
                card.ability.extra.amount = card.ability.extra.amount + 1
                card.ability.extra.limit = 0
                if SMODS.change_play_limit and SMODS.change_discard_limit then
                    SMODS.change_play_limit(1)
                    SMODS.change_discard_limit(1)
                end
                return true
            end
        end
        if context.end_of_round and context.game_over == false and context.main_eval and card.ability.extra.amount > 0 then
            G.hand.config.highlighted_limit = G.hand.config.highlighted_limit - card.ability.extra.amount
            card.ability.extra.limit = 1
            if SMODS.change_play_limit and SMODS.change_discard_limit then
                SMODS.change_play_limit(-card.ability.extra.amount)
                SMODS.change_discard_limit(-card.ability.extra.amount)
            end
            card.ability.extra.amount = 0
        end
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_dusk" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end
}

Partner_API.Partner{
    key = "magnetize",
    name = "Magnetize Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 7, y = 2},
    config = {
        extra = {
            mult = 4
        }
    },
    link_config = {j_steel_joker = 1, j_fuseforce_alloy = 2, j_fuseforce_fortified = 3},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    if link_level then key = key.."_"..link_level end
    if link_level == 3 then
        card.config.center.pos = {x = 9, y = 18}
        --card.config.center.pixel_size = {h = 47}
        card:set_sprites(card.config.center)
    elseif link_level == 2 then
        card.config.center.pos = {x = 8, y = 16}
        --card.config.center.pixel_size = {h = 58}
        card:set_sprites(card.config.center)
    elseif G.GAME.selected_partner then
        card.config.center.pos = {x = 7, y = 2}
        --card.config.center.pixel_size = {h = 58}
        card:set_sprites(card.config.center)
    end
        return {
            key = key,
            vars = {
            card.ability.extra.mult
            }
        }
    end,
    calculate = function(self, card, context)
        if context.setting_blind then
            local link_level = self:get_link_level()
            if link_level then
                local valid_cards = {}
                local steel_card = nil
                local gold_card = nil
                for _, playing_card in ipairs(G.playing_cards) do
                    if not next(SMODS.get_enhancements(playing_card)) then
                        valid_cards[#valid_cards + 1] = playing_card
                    end
                end
                if valid_cards then
                    steel_card = pseudorandom_element(valid_cards, 'steel')
                    gold_card = pseudorandom_element(valid_cards, 'gold')
                end
                if steel_card then
                    steel_card:set_ability('m_steel')
                end
                if gold_card and (link_level == 2 or next(SMODS.find_card('j_fuseforce_alloy'))) then
                    gold_card:set_ability('m_gold')
                end
            end
            if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit - 1 and (link_level == 2 or next(SMODS.find_card('j_fuseforce_alloy'))) then
                G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 2
                return {
                    message = localize('k_plus_tarot'),
                    message_card = card,
                    func = function() -- This is for timing purposes, everything here runs after the message
                        G.E_MANAGER:add_event(Event({
                            func = (function()
                                SMODS.add_card {
                                    area = G.consumeables,
                                    set = 'Tarot',
                                    key = 'c_chariot',
                                    key_append = 'alloy' -- Optional, useful for manipulating the random seed and checking the source of the creation in `in_pool`.
                                }
                                SMODS.add_card {
                                    area = G.consumeables,
                                    set = 'Tarot',
                                    key = 'c_devil',
                                    key_append = 'alloy' -- Optional, useful for manipulating the random seed and checking the source of the creation in `in_pool`.
                                }
                                G.GAME.consumeable_buffer = 0
                                return true
                            end)
                        }))
                    end
                }
            elseif #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                return {
                    message = localize('k_plus_tarot'),
                    message_card = card,
                    func = function() -- This is for timing purposes, everything here runs after the message
                        G.E_MANAGER:add_event(Event({
                            func = (function()
                                SMODS.add_card {
                                    area = G.consumeables,
                                    set = 'Tarot',
                                    key = 'c_chariot',
                                    key_append = 'build' -- Optional, useful for manipulating the random seed and checking the source of the creation in `in_pool`.
                                }
                                G.GAME.consumeable_buffer = 0
                                return true
                            end)
                        }))
                    end
                }
            end
        end
        if context.individual and context.cardarea == G.play and (context.other_card.ability.effect == 'Stone Card' or SMODS.has_enhancement(context.other_card, 'm_stone')) then
            local link_level = self:get_link_level()
            if link_level == 3 then
                return {
                    mult = card.ability.extra.mult
                }
            end
        end
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_steel_joker" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end
}

Partner_API.Partner{
    key = "incorporeal",
    name = "Incorporeal Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 2, y = 3},
    link_config = {j_scary_face = 1, j_fuse_uncanny_face = 2},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    if link_level then key = key.."_1" end
    --if link_level then key = key.."_"..link_level end
    if link_level == 2 then
        card.config.center.pos = {x = 4, y = 18}
        card:set_sprites(card.config.center)
    elseif G.GAME.selected_partner then
        card.config.center.pos = {x = 2, y = 3}
        card:set_sprites(card.config.center)
    end
        return {
            key = key,
            vars = {
            link_level
            }
        }
    end,
    calculate = function(self, card, context)
        if context.check_enhancement and context.other_card.base then
        local link_level = self:get_link_level()
            if (context.other_card.base.value == "Jack" or context.other_card.base.value == "Queen" or context.other_card.base.value == "King") and link_level then
                return {
                    m_wild = true -- make cards function as wild cards
                }
            end
        end
        if context.before then
        local link_level = self:get_link_level()
            for _, scored_card in ipairs(context.scoring_hand) do
                if scored_card.base.value == "Ace" and link_level == 2 then
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            scored_card:juice_up()
                            assert(SMODS.modify_rank(scored_card, -1))
                            return true
                        end
                    }))
                elseif scored_card.base.value == "10" and link_level == 2 then
                    G.E_MANAGER:add_event(Event({
                        func = function()
                            scored_card:juice_up()
                            assert(SMODS.modify_rank(scored_card, 1))
                            return true
                        end
                    }))
                end
            end
        end
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_scary_face" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end
}

local card_is_face_ref = Card.is_face
function Card:is_face(from_boss, ...)
    if G.GAME.selected_partner == "pnr_partforce_incorporeal" and G.play and (self.ability.effect == 'Wild Card' or SMODS.has_enhancement(self, 'm_wild')) then return self:get_id() end
    return card_is_face_ref(self, from_boss, ...)
end

Partner_API.Partner{
    key = "invert",
    name = "Invert Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 3, y = 3},
    config = {
        extra = {
            stored = 0,
            stored_key = nil,
            stored_type = nil
        }
    },
    link_config = {j_abstract = 1, j_fuse_dementia_joker = 2, j_fuseforce_horizontal = 3},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    local suit = G.deck and G.deck.cards[1] and G.deck.cards[#G.deck.cards].base.suit or 'Spades'
    if link_level == 1 or link_level == 2 or link_level == 3 then key = key.."_"..link_level end
    if link_level == 3 then
        card.config.center.pos = {x = 6, y = 18}
        card:set_sprites(card.config.center)
    elseif link_level == 2 then
        card.config.center.pos = {x = 2, y = 18}
        card:set_sprites(card.config.center)
    elseif G.GAME.selected_partner then
        card.config.center.pos = {x = 3, y = 3}
        card:set_sprites(card.config.center)
    end
        return {
            key = key,
            vars = {
            1 + ((G.deck and G.deck.cards[1] and G.deck.cards[#G.deck.cards].base.id or 11) /20),
            colours = { G.C.SUITS[suit] }
            }
        }
    end,
    calculate = function(self, card, context)
        if context.partner_click and G.jokers and #G.jokers.highlighted == 1 then
            local joker = G.jokers.highlighted[1]
            local link_level = self:get_link_level()
            if card.ability.extra.stored == 0 and joker.edition and (link_level or joker.edition.key == "e_negative") then
                card.ability.extra.stored_key = joker.edition.key
                card.ability.extra.stored_type = joker.edition.type
                joker:set_edition({ false })
                card.ability.extra.stored = 1
            elseif card.ability.extra.stored == 1 and not joker.edition then
                --local the_edition = card.ability.extra.stored_type
                joker:set_edition({ type = card.ability.extra.stored_type })
                card.ability.extra.stored = 0
                card.ability.extra.stored_key = nil
                card.ability.extra.stored_type = nil
            end
        end
        if context.card_added and context.card.ability.set == 'Joker' and context.card.fuseforce_bought ~= true
        and not (context.card.config.center.config.rarity == 5
        or context.card.config.center.rarity == "fuse_fusion"
        or context.card.config.center.rarity == "fuseforce_leg_fusion"
        or context.card.config.center.rarity == "tsun_leg_fusion"
        or context.card.config.center.rarity == "tsun_gold_legendary"
        or context.card.config.center.rarity == "fuseforce_gold_fusion"
        or context.card.config.center.rarity == "tsun_gold_fusion") then
            local joker = context.card
            local link_level = self:get_link_level()
            local random_edition = 'e_negative'
            if SMODS.pseudorandom_probability(card, 'negative', 99, 100, 'polished', true) then
                random_edition = SMODS.poll_edition { key = "polished", guaranteed = true, no_negative = true }
            end
            if not joker.edition and link_level and (link_level == 2 or next(SMODS.find_card('j_fuse_dementia_joker'))) then
                joker:set_edition(random_edition)
            end
        end
        if context.joker_main then
            local link_level = self:get_link_level()
            if link_level and link_level == 3 then
                return {
                    xmult = 1 + ((G.deck and G.deck.cards[1] and G.deck.cards[#G.deck.cards].base.id or 11) /20)
                }
            end
        end
    end,
    draw = function(self, card, layer)
        if card.ability.extra.stored == 1 and card.ability.extra.stored_type ~= nil then
            card.children.center:draw_shader(card.ability.extra.stored_type, nil, card.ARGS.send_to_shader)
        end
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_abstract" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end
}

Partner_API.Partner{
    key = "devisable",
    name = "Devisable Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 8, y = 3},
    config = {
        extra = {
            hands = 1,
            discard = 0
        }
    },
    link_config = {j_even_steven = 1, j_fuse_dynamic_duo = 2},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    if link_level then key = key.."_"..link_level end
    if link_level == 2 then
        card.config.center.pos = {x = 5, y = 18}
        card:set_sprites(card.config.center)
    elseif G.GAME.selected_partner then
        card.config.center.pos = {x = 8, y = 3}
        card:set_sprites(card.config.center)
    end
        return {
            key = key,
            vars = {
            card.ability.extra.hands
            }
        }
    end,
    calculate = function(self, card, context)
        if context.before and G.GAME.current_round.hands_played == 0 then
            local link_level = self:get_link_level()
            local odd = 0
            local even = 0
            local face = 0
            for _, scored_card in ipairs(context.scoring_hand) do
                if (scored_card:get_id() == 11 or scored_card:get_id() == 12 or scored_card:get_id() == 13) and not scored_card.debuff then
                    face = 1
                end
                if (scored_card:get_id() == 10 or scored_card:get_id() == 8 or scored_card:get_id() == 6 or scored_card:get_id() == 4 or scored_card:get_id() == 2) and not scored_card.debuff then
                    even = 1
                end
                if (scored_card:get_id() == 9 or scored_card:get_id() == 7 or scored_card:get_id() == 5 or scored_card:get_id() == 3 or scored_card:get_id() == 14) and not scored_card.debuff then
                    odd = 1
                end
            end
            if (link_level == 2 and face == 0) or (face == 0 and odd == 0 and even == 1) then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        ease_hands_played(card.ability.extra.hands)
                        return true
                    end,
                }))
            end
        end
        if context.discard and G.GAME.current_round.discards_used <= 0 then
            local link_level = self:get_link_level()
            local odd = 0
            local even = 0
            local face = 0
            --for _, discarded_card in ipairs(context.full_hand[#context.full_hand]) do
            for _, discarded_card in ipairs(context.full_hand) do
                if (discarded_card:get_id() == 11 or discarded_card:get_id() == 12 or discarded_card:get_id() == 13) and not discarded_card.debuff then
                    face = 1
                end
                if (discarded_card:get_id() == 10 or discarded_card:get_id() == 8 or discarded_card:get_id() == 6 or discarded_card:get_id() == 4 or discarded_card:get_id() == 2) and not discarded_card.debuff then
                    even = 1
                end
                if (discarded_card:get_id() == 9 or discarded_card:get_id() == 7 or discarded_card:get_id() == 5 or discarded_card:get_id() == 3 or discarded_card:get_id() == 14) and not discarded_card.debuff then
                    odd = 1
                end
            end
            if (link_level == 2 and face == 0) or (link_level and face == 0 and odd == 1 and even == 0) then
                card.ability.extra.discard = 1
            end
        end
        if context.drawing_cards and card.ability.extra.discard == 1 then
            card.ability.extra.discard = 0
            G.E_MANAGER:add_event(Event({
				func = function()
					ease_discard(1)
					return true
				end,
			}))
        end
        --if context.first_hand_drawn then
            --local eval = function() return G.GAME.current_round.hands_played == 0 end
            --juice_card_until(card, eval, true)
        --end
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_even_steven" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end
}

Partner_API.Partner{
    key = "divergent",
    name = "Divergent Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 9, y = 3},
    config = {
        extra = {
            hands = 1,
            discard = 0
        }
    },
    link_config = {j_odd_todd = 1, j_fuse_dynamic_duo = 2},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    if link_level then key = key.."_"..link_level end
    if link_level == 2 then
        card.config.center.pos = {x = 5, y = 18}
        card:set_sprites(card.config.center)
    elseif G.GAME.selected_partner then
        card.config.center.pos = {x = 9, y = 3}
        card:set_sprites(card.config.center)
    end
        return {
            key = key,
            vars = {
            card.ability.extra.hands
            }
        }
    end,
    calculate = function(self, card, context)
        if context.before and G.GAME.current_round.hands_played == 0 then
            local link_level = self:get_link_level()
            local odd = 0
            local even = 0
            local face = 0
            for _, scored_card in ipairs(context.scoring_hand) do
                if (scored_card:get_id() == 11 or scored_card:get_id() == 12 or scored_card:get_id() == 13) and not scored_card.debuff then
                    face = 1
                end
                if (scored_card:get_id() == 10 or scored_card:get_id() == 8 or scored_card:get_id() == 6 or scored_card:get_id() == 4 or scored_card:get_id() == 2) and not scored_card.debuff then
                    even = 1
                end
                if (scored_card:get_id() == 9 or scored_card:get_id() == 7 or scored_card:get_id() == 5 or scored_card:get_id() == 3 or scored_card:get_id() == 14) and not scored_card.debuff then
                    odd = 1
                end
            end
            if (link_level == 2 and face == 0) or (face == 0 and odd == 1 and even == 0) then
                G.E_MANAGER:add_event(Event({
                    func = function()
                        ease_hands_played(card.ability.extra.hands)
                        return true
                    end,
                }))
            end
        end
        if context.discard and G.GAME.current_round.discards_used <= 0 then
            local link_level = self:get_link_level()
            local odd = 0
            local even = 0
            local face = 0
            --for _, discarded_card in ipairs(context.full_hand[#context.full_hand]) do
            for _, discarded_card in ipairs(context.full_hand) do
                if (discarded_card:get_id() == 11 or discarded_card:get_id() == 12 or discarded_card:get_id() == 13) and not discarded_card.debuff then
                    face = 1
                end
                if (discarded_card:get_id() == 10 or discarded_card:get_id() == 8 or discarded_card:get_id() == 6 or discarded_card:get_id() == 4 or discarded_card:get_id() == 2) and not discarded_card.debuff then
                    even = 1
                end
                if (discarded_card:get_id() == 9 or discarded_card:get_id() == 7 or discarded_card:get_id() == 5 or discarded_card:get_id() == 3 or discarded_card:get_id() == 14) and not discarded_card.debuff then
                    odd = 1
                end
            end
            if (link_level == 2 and face == 0) or (link_level and face == 0 and odd == 0 and even == 1) then
                card.ability.extra.discard = 1
            end
        end
        if context.drawing_cards and card.ability.extra.discard == 1 then
            card.ability.extra.discard = 0
            G.E_MANAGER:add_event(Event({
				func = function()
					ease_discard(1)
					return true
				end,
			}))
        end
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_odd_todd" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end
}

Partner_API.Partner{
    key = "darken",
    name = "Darken Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 2, y = 10},
    config = {
        extra = {
            cost = 3
        }
    },
    link_config = {j_blackboard = 1, j_fuseforce_school_club = 2, j_fuseforce_black_hearted = 3},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    --if link_level == 2 or link_level == 3 then key = key.."_"..link_level end
    if link_level == 3 then
        card.config.center.pos = {x = 7, y = 16}
        card:set_sprites(card.config.center)
    elseif G.GAME.selected_partner then
        card.config.center.pos = {x = 2, y = 10}
        card:set_sprites(card.config.center)
    end
        return {
            key = key,
            vars = {
            card.ability.extra.cost - ((link_level and 2) or 0)
            }
        }
    end,
    calculate = function(self, card, context)
        if context.partner_click and #G.consumeables.highlighted == 1 then
            local suitor = G.consumeables.highlighted[1]
            local link_level = self:get_link_level()
            if (to_big(G.GAME.dollars) - to_big(G.GAME.bankrupt_at)) >= to_big(card.ability.extra.cost - ((link_level and 2) or 0)) then
                if suitor.config.center_key == 'c_star' then
                    ease_dollars(-card.ability.extra.cost + ((link_level and 2) or 0))
                    G.E_MANAGER:add_event(Event({
                        trigger = 'after',
                        delay = 0.4,
                        func = function() 
                            local edition = suitor.edition and suitor.edition.key or nil
                            suitor:start_dissolve()
                            local new_suitor = SMODS.create_card({area = G.consumeables, set = 'Tarot', key = 'c_moon', edition = edition})
                            new_suitor:add_to_deck()
                            G.consumeables:emplace(new_suitor)
                            return true
                        end
                    }))
                elseif suitor.config.center_key == 'c_sun' then
                    ease_dollars(-card.ability.extra.cost + ((link_level and 2) or 0))
                    G.E_MANAGER:add_event(Event({
                        trigger = 'after',
                        delay = 0.4,
                        func = function() 
                            local edition = suitor.edition and suitor.edition.key or nil
                            suitor:start_dissolve()
                            local new_suitor = SMODS.create_card({area = G.consumeables, set = 'Tarot', key = 'c_world', edition = edition})
                            new_suitor:add_to_deck()
                            G.consumeables:emplace(new_suitor)
                            return true
                        end
                    }))               
                end
            end
        end
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_blackboard" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end
}

Partner_API.Partner{
    key = "666",
    name = "666 Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 8, y = 10},
    config = {
        extra = {
            odds = 6,
            straight_flush_count = 0,
            chosen_spectral = nil
        }
    },
    link_config = {j_sixth_sense = 1, j_fuseforce_clairvoyant = 2, j_fuseforce_paranormal = 3},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'hexxed')
    if link_level then key = key.."_"..link_level end
    if link_level == 3 then
        card.config.center.pos = {x = 3, y = 18}
        card:set_sprites(card.config.center)
    elseif link_level == 2 then
        card.config.center.pos = {x = 0, y = 16}
        card:set_sprites(card.config.center)
    elseif G.GAME.selected_partner then
        card.config.center.pos = {x = 8, y = 10}
        card:set_sprites(card.config.center)
    end
        return {
            key = key,
            vars = {
            numerator * ((link_level and 2) or 1),
            denominator
            }
        }
    end,
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and context.other_card:get_id() == 6 then
            card.ability.extra.chosen_spectral = nil
            local link_level = self:get_link_level()
            if SMODS.pseudorandom_probability(card, 'hexxed', 1 * ((link_level and 2) or 1), card.ability.extra.odds, 'hexxed', false) then
                local spectrals = {}
                for i = 1, #G.consumeables.cards do
                    if G.consumeables.cards[i].ability.set == 'Spectral' then
                        spectrals[#spectrals + 1] = G.consumeables.cards[i]
                    end
                end                    
                if link_level and #spectrals > 0 then
                    card.ability.extra.chosen_spectral = pseudorandom_element(spectrals, 'hexxed')
                end
                if (card.ability.extra.chosen_spectral and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit) or (card.ability.extra.chosen_spectral and card.ability.extra.chosen_spectral.edition and card.ability.extra.chosen_spectral.edition.key == "e_negative") then
                    G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                    local copied_spectral = copy_card(card.ability.extra.chosen_spectral)
                    return {
                        extra = {
                            message = localize('k_copied_ex'),
                            colour = G.C.SECONDARY_SET.Spectral,
                            message_card = card,
                            func = (function()
                                G.consumeables:emplace(copied_spectral)
                                G.GAME.consumeable_buffer = 0
                                return true
                            end)
                        },
                    }
                elseif #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                    G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                    return {
                        extra = {
                            message = localize('k_plus_spectral'),
                            colour = G.C.SECONDARY_SET.Spectral,
                            message_card = card,
                            func = function() -- This is for timing purposes, everything here runs after the message
                                G.E_MANAGER:add_event(Event({
                                    func = (function()
                                        SMODS.add_card {
                                            set = "Spectral",
                                            key_append = 'hexxed' -- Optional, useful for manipulating the random seed and checking the source of the creation in `in_pool`.
                                        }
                                        G.GAME.consumeable_buffer = 0
                                        return true
                                    end)
                                }))
                            end
                        },
                    }
                else
                    return { message = localize('k_no_room_ex'), message_card = card }
                end
            end
        end
        if context.joker_main and next(context.poker_hands['Straight Flush']) then
            local link_level = self:get_link_level()
            if (link_level == 2 or next(SMODS.find_card('j_fuseforce_clairvoyant'))) then
                card.ability.extra.straight_flush_count = card.ability.extra.straight_flush_count + 1
            end
        end
        if context.starting_shop then
            local link_level = self:get_link_level()
            if link_level == 3 and card.ability.extra.straight_flush_count >= 1 then
                G.E_MANAGER:add_event(Event({func = function()
                    local key = "p_arcana_normal_"..(math.random(1, 4))
                    local _card = Card(G.shop_booster.T.x+G.shop_booster.T.w/2, G.shop_booster.T.y, G.CARD_W*1.27, G.CARD_H*1.27, G.P_CARDS.empty, G.P_CENTERS[key], {bypass_discovery_center = true, bypass_discovery_ui = true})
                    local key2 = "p_spectral_mega_1"
                    local _card2 = Card(G.shop_booster.T.x+G.shop_booster.T.w/2, G.shop_booster.T.y, G.CARD_W*1.27, G.CARD_H*1.27, G.P_CARDS.empty, G.P_CENTERS[key2], {bypass_discovery_center = true, bypass_discovery_ui = true})
                    create_shop_card_ui(_card, "Booster", G.shop_booster)
                    _card:start_materialize()
                    G.shop_booster:emplace(_card)
                    _card.ability.couponed = true
                    _card:set_cost()
                    create_shop_card_ui(_card2, "Booster", G.shop_booster)
                    _card2:start_materialize()
                    G.shop_booster:emplace(_card2)
                    _card2.ability.couponed = true
                    _card2:set_cost()
                    card.ability.extra.straight_flush_count = 0
                return true end}))
                card_eval_status_text(card, "extra", nil, nil, nil, {message = localize("k_booster"), colour = G.C.PURPLE})
            elseif link_level == 3 then
                G.E_MANAGER:add_event(Event({func = function()
                    local key = "p_arcana_normal_"..(math.random(1, 4))
                    local _card = Card(G.shop_booster.T.x+G.shop_booster.T.w/2, G.shop_booster.T.y, G.CARD_W*1.27, G.CARD_H*1.27, G.P_CARDS.empty, G.P_CENTERS[key], {bypass_discovery_center = true, bypass_discovery_ui = true})
                    create_shop_card_ui(_card, "Booster", G.shop_booster)
                    _card:start_materialize()
                    G.shop_booster:emplace(_card)
                    _card.ability.couponed = true
                    _card:set_cost()
                return true end}))
                card_eval_status_text(card, "extra", nil, nil, nil, {message = localize("k_booster"), colour = G.C.PURPLE})
            elseif card.ability.extra.straight_flush_count >= 1 then
                G.E_MANAGER:add_event(Event({func = function()
                    local key = "p_spectral_mega_1"
                    local _card = Card(G.shop_booster.T.x+G.shop_booster.T.w/2, G.shop_booster.T.y, G.CARD_W*1.27, G.CARD_H*1.27, G.P_CARDS.empty, G.P_CENTERS[key], {bypass_discovery_center = true, bypass_discovery_ui = true})
                    create_shop_card_ui(_card, "Booster", G.shop_booster)
                    _card:start_materialize()
                    G.shop_booster:emplace(_card)
                    _card.ability.couponed = true
                    _card:set_cost()
                    card.ability.extra.straight_flush_count = 0
                return true end}))
                card_eval_status_text(card, "extra", nil, nil, nil, {message = localize("k_booster"), colour = G.C.PURPLE})
            end
        end
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_sixth_sense" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end
}

Partner_API.Partner{
    key = "forwards",
    name = "Forwards Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 2, y = 11},
    config = {
        extra = {
            chips = 0,
            chips_mod = 5,
            mult = 10
        }
    },
    link_config = {j_green_joker = 1, j_fuse_flag_bearer = 2, j_fuseforce_greener_joker = 3},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    if link_level == 2 or link_level == 3 then key = key.."_"..link_level end
    if link_level == 3 then
        card.config.center.pos = {x = 1, y = 19}
        card:set_sprites(card.config.center)
    elseif link_level == 2 then
        card.config.center.pos = {x = 2, y = 19}
        card:set_sprites(card.config.center)
    elseif G.GAME.selected_partner then
        card.config.center.pos = {x = 2, y = 11}
        card:set_sprites(card.config.center)
    end
        return {
            key = key,
            vars = {
            card.ability.extra.chips,
            card.ability.extra.chips_mod * ((link_level and 2) or 1),
            card.ability.extra.mult,
            card.ability.extra.mult * G.GAME.current_round.discards_left
            }
        }
    end,
    calculate = function(self, card, context)
        if context.initial_scoring_step then
            local link_level = self:get_link_level()
            if (link_level == 2 or next(SMODS.find_card('j_fuse_flag_bearer'))) then
                return {
                    mult = card.ability.extra.mult * G.GAME.current_round.discards_left
                }
            end
        end
        if context.before then
            local link_level = self:get_link_level()
            if link_level then
                card.ability.extra.chips = card.ability.extra.chips + (card.ability.extra.chips_mod * 2)
                --card_eval_status_text(card, "extra", nil, nil, nil, {message = localize("k_upgrade_ex"), colour = G.C.CHIPS})
            else
                card.ability.extra.chips = card.ability.extra.chips + card.ability.extra.chips_mod
                --card_eval_status_text(card, "extra", nil, nil, nil, {message = localize("k_upgrade_ex"), colour = G.C.CHIPS})
            end
        end
        if context.discard and context.other_card == context.full_hand[#context.full_hand] then
            local link_level = self:get_link_level()
            local prev_chips = card.ability.extra.chips
            --local chippy = card.ability.extra.chips_mod * ((link_level and 2) or 1)
            card.ability.extra.chips = math.max(0, card.ability.extra.chips - (card.ability.extra.chips_mod * ((link_level and 2) or 1)))
            if card.ability.extra.chips ~= prev_chips then
                card_eval_status_text(card, "extra", nil, nil, nil,
                {message = localize { type = 'variable', key = 'a_chips_minus', vars = { card.ability.extra.chips_mod * ((link_level and 2) or 1) } },
                colour = G.C.CHIPS})
            --    return {
            --        message = localize { type = 'variable', key = 'a_chips_minus', vars = { chippy } },
            --        colour = G.C.RED
            --    }
            end
        end
        if context.joker_main then
            return {
                chips = card.ability.extra.chips
            }
        end
        if context.setting_blind then
            local link_level = self:get_link_level()
            if link_level == 3 then
                local valid_cards = {}
                local wild_card = nil
                for _, playing_card in ipairs(G.playing_cards) do
                    if not next(SMODS.get_enhancements(playing_card)) then
                        valid_cards[#valid_cards + 1] = playing_card
                    end
                end
                if valid_cards then
                    wild_card = pseudorandom_element(valid_cards, 'flower')
                end
                if wild_card then
                    wild_card:set_ability('m_wild')
                end
                if #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
                    G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                    return {
                        message = localize('k_plus_tarot'),
                        message_card = card,
                        func = function() -- This is for timing purposes, everything here runs after the message
                            G.E_MANAGER:add_event(Event({
                                func = (function()
                                    SMODS.add_card {
                                        area = G.consumeables,
                                        set = 'Tarot',
                                        key = 'c_lovers',
                                        key_append = 'flower' -- Optional, useful for manipulating the random seed and checking the source of the creation in `in_pool`.
                                    }
                                    G.GAME.consumeable_buffer = 0
                                    return true
                                end)
                            }))
                        end
                    }
                end
            end
        end
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_green_joker" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end
}

Partner_API.Partner{
    key = "polished",
    name = "Polished Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 1, y = 12},
    config = {
        extra = {
            stored = 0,
            stored_key = nil,
            stored_type = nil,
            mult = 21
        }
    },
    link_config = {j_riff_raff = 1, j_fuse_dementia_joker = 2, j_fuseforce_card_collection = 3},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    if link_level == 1 or link_level == 2 or link_level == 3 then key = key.."_"..link_level end
    if link_level == 3 then
        card.config.center.pos = {x = 7, y = 18}
        card:set_sprites(card.config.center)
    elseif link_level == 2 then
        card.config.center.pos = {x = 2, y = 18}
        card:set_sprites(card.config.center)
    elseif G.GAME.selected_partner then
        card.config.center.pos = {x = 1, y = 12}
        card:set_sprites(card.config.center)
    end
        return {
            key = key,
            vars = {
            card.ability.extra.mult
            }
        }
    end,
    calculate = function(self, card, context)
        if context.partner_click and G.jokers and #G.jokers.highlighted == 1 then
            local joker = G.jokers.highlighted[1]
            local link_level = self:get_link_level()
            if card.ability.extra.stored == 0 and joker.edition and (link_level == 2 or next(SMODS.find_card('j_fuse_dementia_joker'))) then
                card.ability.extra.stored_key = joker.edition.key
                card.ability.extra.stored_type = joker.edition.type
                joker:set_edition({ false })
                card.ability.extra.stored = 1
            elseif card.ability.extra.stored == 1 and not joker.edition then
                joker:set_edition({ type = card.ability.extra.stored_type })
                card.ability.extra.stored = 0
                card.ability.extra.stored_key = nil
                card.ability.extra.stored_type = nil
            end
        end
        if context.modify_shop_card or context.modify_booster_card then
            if context.card and context.card.ability.set == 'Joker' then
                context.card.fuseforce_bought = true
                --return true
            end
        end
        if context.card_added and context.card.ability.set == 'Joker' and context.card.fuseforce_bought ~= true
        and not (context.card.config.center.config.rarity == 5
        or context.card.config.center.rarity == "fuse_fusion"
        or context.card.config.center.rarity == "fuseforce_leg_fusion"
        or context.card.config.center.rarity == "tsun_leg_fusion"
        or context.card.config.center.rarity == "tsun_gold_legendary"
        or context.card.config.center.rarity == "fuseforce_gold_fusion"
        or context.card.config.center.rarity == "tsun_gold_fusion") then
            local joker = context.card
            local link_level = self:get_link_level()
            local random_edition = SMODS.poll_edition { key = "polished", guaranteed = true, no_negative = true }
            if link_level and SMODS.pseudorandom_probability(card, 'negative', 1, 100, 'polished', true) then
                random_edition = 'e_negative'
            end
            if not joker.edition then
                --G.E_MANAGER:add_event(Event({
                    --func = (function()
                        joker:set_edition(random_edition)
                        --return true
                    --end)
                --}))
            end
        end
        if context.other_joker and context.other_joker.config.center.rarity == 2 then
            local link_level = self:get_link_level()
            if link_level == 3 then
                return {
                    mult = card.ability.extra.mult,
                    card = card
                }
            end
        end
    end,
    draw = function(self, card, layer)
        if card.ability.extra.stored == 1 and card.ability.extra.stored_type ~= nil then
            card.children.center:draw_shader(card.ability.extra.stored_type, nil, card.ARGS.send_to_shader)
        end
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_riff_raff" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end
}

Partner_API.Partner{
    key = "bindle",
    name = "Bindle Partner",
    unlocked = false,
    discovered = true,
    atlas = "partforce_partners",
    pos = {x = 7, y = 3},
    config = {
        extra = {
            slots = 1,
            tarot = 0,
            cost = 10
        }
    },
    link_config = {j_cartomancer = 1, j_fuseforce_soothsayer = 2},
    loc_vars = function(self, info_queue, card)
    local link_level = self:get_link_level()
    local key = self.key
    if link_level then key = key.."_"..link_level end
    if link_level == 2 then
        card.config.center.pos = {x = 2, y = 16}
        card:set_sprites(card.config.center)
    elseif G.GAME.selected_partner then
        card.config.center.pos = {x = 7, y = 3}
        card:set_sprites(card.config.center)
    end
        return {
            key = key,
            vars = {
            card.ability.extra.slots,
            card.ability.extra.tarot,
            card.ability.extra.cost
            }
        }
    end,
    calculate = function(self, card, context)
        if context.using_consumeable and context.consumeable.ability.set == "Tarot" then
            card.ability.extra.tarot = card.ability.extra.tarot + 1
            return {
                message = localize('k_plus_tarot'), colour = G.C.PURPLE
            }
        end
        if context.partner_click and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit then
            local link_level = self:get_link_level()
            if link_level and card.ability.extra.tarot >= card.ability.extra.cost then
                card.ability.extra.tarot = card.ability.extra.tarot - 10
                G.E_MANAGER:add_event(Event({
                    trigger = 'after',
                    delay = 0.4,
                    func = function() 
                        local spawn_fool = SMODS.create_card({area = G.consumeables, set = 'Tarot', key = 'c_fool'})
                        spawn_fool:add_to_deck()
                        G.consumeables:emplace(spawn_fool)
                        return true
                    end
                }))
            end
        end
        if context.starting_shop then
            local link_level = self:get_link_level()
            if link_level == 2 then
                G.E_MANAGER:add_event(Event({func = function()
                    local planet_key = "p_celestial_normal_"..(math.random(1, 4))
                    local booster = Card(G.shop_booster.T.x+G.shop_booster.T.w/2, G.shop_booster.T.y, G.CARD_W*1.27, G.CARD_H*1.27, G.P_CARDS.empty, G.P_CENTERS[planet_key],
                    {bypass_discovery_center = true, bypass_discovery_ui = true})
                    create_shop_card_ui(booster, "Booster", G.shop_booster)
                    booster:start_materialize()
                    G.shop_booster:emplace(booster)
                    booster.ability.couponed = true
                    booster:set_cost()
                return true end}))
                card_eval_status_text(card, "extra", nil, nil, nil, {message = localize("k_booster"), colour = G.C.PURPLE})
            end
        end
    end,
    calculate_begin = function(self, card)
        if G.consumeables then G.consumeables.config.card_limit = G.consumeables.config.card_limit + 1 end
    end,
    check_for_unlock = function(self, args)
        for _, v in pairs(G.P_CENTER_POOLS["Joker"]) do
            if v.key == "j_cartomancer" then
                if get_joker_win_sticker(v, true) >= 8 then
                    return true
                end
                break
            end
        end
    end
}
