
/*
 * REminiscence - Flashback interpreter
 * Copyright (C) 2005-2019 Gregory Montoir (cyx@users.sourceforge.net)
 */

#include "game.h"
#include "authoring_hooks.h"
#include "resource.h"
#include "util.h"

void Game::col_prepareRoomState() {
	memset(_col_activeCollisionSlots, 0xFF, sizeof(_col_activeCollisionSlots));
	if (_currentRoom >= 64) {
		_col_currentLeftRoom = _col_currentRightRoom = 0xFF;
		return;
	}
	_col_currentLeftRoom = _res._ctData[CT_LEFT_ROOM + _currentRoom];
	_col_currentRightRoom = _res._ctData[CT_RIGHT_ROOM + _currentRoom];
	for (int i = 0; i != _col_curPos; ++i) {
		CollisionSlot *_di = _col_slotsTable[i];
		uint8_t room = _di->ct_pos / 64;
		if (room == _currentRoom) {
			_col_activeCollisionSlots[0x30 + (_di->ct_pos & 0x3F)] = i;
		} else if (room == _col_currentLeftRoom) {
			_col_activeCollisionSlots[0x00 + (_di->ct_pos & 0x3F)] = i;
		} else if (room == _col_currentRightRoom) {
			_col_activeCollisionSlots[0x60 + (_di->ct_pos & 0x3F)] = i;
		}
	}
#ifdef DEBUG_COLLISION
	printf("---\n");
	for (int y = 0; y < 7; ++y) {
		for (int x = 0; x < 16; ++x) {
			printf("%d", _res._ctData[0x100 + _currentRoom * 0x70 + y * 16 + x]);
		}
		printf("\n");
	}
#endif
}

void Game::col_clearState() {
	// Most rooms occupy only a handful of cells. Each occupied cell owns
	// one head in the table, regardless of how many actors overlap there.
	for (unsigned slot = 0; slot < _col_curPos; ++slot)
		_col_slotByCell[_col_slotsTable[slot]->ct_pos] = 0xFF;
	_col_curPos = 0;
	_col_curSlot = _col_slots;
}

void Game::col_preparePiegeState(LivePGE *pge) {
	debug(DBG_COL, "Game::col_preparePiegeState() pge_num=%ld", pge - &_pgeLive[0]);
	CollisionSlot *ct_slot1, *ct_slot2;
	// No actor may retain a stale slot from the previous frame if the pool
	// fills up or its first cell is outside the visible rooms.
	pge->collision_slot = 0xFF;
	if (pge->init_PGE->collision_data_len == 0) {
		return;
	}
	int i = 0;
	ct_slot1 = 0;
	for (int c = 0; c < pge->init_PGE->collision_data_len; ++c) {
		ct_slot2 = _col_curSlot;
		if (ct_slot2 + 1 > &_col_slots[255])
			return;
		_col_curSlot = ct_slot2 + 1;
		const uint16_t pos = col_getGridPos(pge, i);
		if (pos == 0xFFFF)
			return;
		ct_slot2->ct_pos = pos;
		ct_slot2->live_pge = pge;
		ct_slot2->index = 0xFFFF;
		int16_t _ax = col_findSlot(pos);
		if (_ax >= 0) {
			ct_slot2->prev_slot = _col_slotsTable[_ax];
			_col_slotsTable[_ax] = ct_slot2;
			if (ct_slot1 == 0) {
				pge->collision_slot = _ax;
			} else {
				ct_slot1->index = _ax;
			}
			LivePGE *temp_pge = ct_slot2->live_pge;
			if (temp_pge->flags & 0x80) {
				_pge_liveTable2[temp_pge->index] = temp_pge;
				temp_pge->flags |= 4;
			}
			if (ct_slot2->prev_slot) {
				temp_pge = ct_slot2->prev_slot->live_pge;
				if (temp_pge->flags & 0x80) {
					_pge_liveTable2[temp_pge->index] = temp_pge;
					temp_pge->flags |= 4;
				}
			}
		} else {
			ct_slot2->prev_slot = 0;
			_col_slotByCell[pos] = _col_curPos;
			_col_slotsTable[_col_curPos] = ct_slot2;
			if (ct_slot1 == 0) {
				pge->collision_slot = _col_curPos;
			} else {
				ct_slot1->index = _col_curPos;
			}
			_col_curPos++;
		}
		ct_slot1 = ct_slot2;
		i += 0x10;
	}
}

uint16_t Game::col_getGridPos(LivePGE *pge, int16_t dx) {
	int x = pge->pos_x + dx;
	int y = pge->pos_y;

	int c = pge->room_location;
	// Native scripts park actors in room 64. They still participate in slot
	// ordering and overlaps there, but have no terrain or neighboring rooms.
	if (c > 64 || (c == 64 && (unsigned(x) >= 256 || unsigned(y) >= 216)))
		return 0xFFFF;

	if (x < 0) {
		c = _res._ctData[CT_LEFT_ROOM + c];
		if (c < 0) return 0xFFFF;
		x += 256;
	} else if (x >= 256) {
		c = _res._ctData[CT_RIGHT_ROOM + c];
		if (c < 0) return 0xFFFF;
		x -= 256;
	} else if (y < 0) {
		c = _res._ctData[CT_UP_ROOM + c];
		if (c < 0) return 0xFFFF;
		y += 216;
	} else if (y >= 216) {
		c = _res._ctData[CT_DOWN_ROOM + c];
		if (c < 0) return 0xFFFF;
		y -= 216;
	}

	x = (x + 8) >> 4;
	y = (y - 8) / 72;
	if ((c >= 64 && pge->room_location != 64) || x < 0 || x > 15 || y < 0 || y > 2) {
		return 0xFFFF;
	} else {
		return y * 16 + x + c * 64;
	}
}

int16_t Game::col_findSlot(int16_t pos) {
	// Shared by actor placement and projectile traces. Preserve the original
	// first slot and linked overlap order, without scanning every occupied cell.
	if (!_col_curPos || unsigned(pos) >= sizeof(_col_slotByCell))
		return -1;
	const uint8_t slot = _col_slotByCell[pos];
	return slot == 0xFF ? -1 : slot;
}

int16_t Game::col_getGridData(LivePGE *pge, int16_t dy, int16_t dx) {
	int room = pge->room_location;
	if (room >= 64)
		return 1;
	int x = _col_currentPiegeGridPosX + (_pge_currentPiegeFacingDir ? -dx : dx);
	int y = _col_currentPiegeGridPosY + dy;
	// The native grid shares an edge row between vertical neighbors. Resolve
	// one seam in the original order, then reject anything beyond that room.
	if (x < 0) {
		room = _res._ctData[CT_LEFT_ROOM + room];
		x += 16;
	} else if (x >= 16) {
		room = _res._ctData[CT_RIGHT_ROOM + room];
		x -= 16;
	} else if (y < 1) {
		room = _res._ctData[CT_UP_ROOM + room];
		y += 6;
	} else if (y >= 7) {
		room = _res._ctData[CT_DOWN_ROOM + room];
		y -= 6;
	}
	if (unsigned(room) >= 64 || unsigned(x) >= 16 || unsigned(y) >= 7)
		return 1;
	return _res._ctData[0x100 + room * 0x70 + y * 16 + x];
}

LivePGE *Game::col_findPiege(LivePGE *pge, uint16_t arg2) {
	if (pge->collision_slot < _col_curPos) {
		CollisionSlot *slot = _col_slotsTable[pge->collision_slot];
		while (slot) {
			if (slot->live_pge == pge) {
				slot = slot->prev_slot;
			} else {
				if (arg2 == 0xFFFF || arg2 == slot->live_pge->init_PGE->object_type) {
					return slot->live_pge;
				} else {
					slot = slot->prev_slot;
				}
			}
		}
	}
	return 0;
}

uint8_t Game::col_findCurrentCollidingObject(LivePGE *pge, uint8_t n1, uint8_t n2, uint8_t n3, LivePGE **pge_out) {
	if (pge_out) {
		*pge_out = pge;
	}
	if (pge->collision_slot < _col_curPos) {
		CollisionSlot *cs = _col_slotsTable[pge->collision_slot];
		while (cs) {
			LivePGE *col_pge = cs->live_pge;
			if (pge_out) {
				*pge_out = col_pge;
			}
			if (col_pge->init_PGE->object_type == n1 ||
				col_pge->init_PGE->object_type == n2 ||
				col_pge->init_PGE->object_type == n3) {
				return col_pge->init_PGE->colliding_icon_num;
			} else {
				cs = cs->prev_slot;
			}
		}
	}
	return 0;
}

int16_t Game::col_detectHit(LivePGE *pge, int16_t arg2, int16_t arg4, col_Callback1 callback1, col_Callback2 callback2, int16_t argA, int16_t argC) {
	debug(DBG_COL, "col_detectHit()");
	int pos_dx, pos_dy, var8, varA;
	int16_t collision_score = 0;
	int8_t pge_room = pge->room_location;
	if (pge_room < 0 || pge_room >= 0x40) {
		return 0;
	}
	int16_t thr = pge->init_PGE->data[0];
	if (thr > 0) {
		pos_dx = -1;
		pos_dy = -1;
	} else {
		pos_dx = 1;
		pos_dy = 1;
		thr = -thr;
	}
	if (_pge_currentPiegeFacingDir) {
		pos_dx = -pos_dx;
	}
	int16_t grid_pos_x = (pge->pos_x + 8) >> 4;
	int16_t grid_pos_y = (pge->pos_y / 72);
	if (grid_pos_x >= -1 && grid_pos_x <= 16 && grid_pos_y >= 0 && grid_pos_y <= 2) {
		grid_pos_y *= 16;
		collision_score = 0;
		var8 = 0;
		varA = 0;
		if (argA != 0) {
			var8 = pos_dy;
			grid_pos_x += pos_dx;
			varA = 1;
		}
		while (varA <= thr) {
			if (grid_pos_x < 0) {
				pge_room = _res._ctData[CT_LEFT_ROOM + pge_room];
				if (unsigned(pge_room) >= 64) break;
				grid_pos_x += 16;
			}
			if (grid_pos_x >= 16) {
				pge_room = _res._ctData[CT_RIGHT_ROOM + pge_room];
				if (unsigned(pge_room) >= 64) break;
				grid_pos_x -= 16;
			}
			int16_t slot = col_findSlot(grid_pos_y + grid_pos_x + pge_room * 64);
			if (slot >= 0) {
				CollisionSlot *cs = _col_slotsTable[slot];
				while (cs) {
					collision_score += (this->*callback1)(cs->live_pge, pge, arg2, arg4);
					cs = cs->prev_slot;
				}
			}
			if ((this->*callback2)(pge, var8, varA, arg2) != 0) {
				break;
			}
			grid_pos_x += pos_dx;
			++varA;
			var8 += pos_dy;
		}
	}
	if (argC == -1) {
		return collision_score;
	} else {
		return 0;
	}
}

int Game::col_detectHitCallback1(LivePGE *pge, int16_t dy, int16_t unk1, int16_t unk2) {
	if (col_getGridData(pge, 1, dy) != 0) {
		return 1;
	} else {
		return 0;
	}
}

int Game::col_detectHitCallback6(LivePGE *pge, int16_t dy, int16_t unk1, int16_t unk2) {
	return 0;
}

int Game::col_detectHitCallback2(LivePGE *pge1, LivePGE *pge2, int16_t unk1, int16_t unk2) {
	if (pge1 != pge2 && (pge1->flags & 4)) {
		if (pge1->init_PGE->object_type == unk2) {
			if ((pge1->flags & 1) == (pge2->flags & 1)) {
				if (col_detectHitCallbackHelper(pge1, unk1) == 0) {
					return 1;
				}
			}
		}
	}
	return 0;
}

int Game::col_detectHitCallback3(LivePGE *pge1, LivePGE *pge2, int16_t unk1, int16_t unk2) {
	if (pge1 != pge2 && (pge1->flags & 4)) {
		if (pge1->init_PGE->object_type == unk2) {
			if ((pge1->flags & 1) != (pge2->flags & 1)) {
				if (col_detectHitCallbackHelper(pge1, unk1) == 0) {
					return 1;
				}
			}
		}
	}
	return 0;
}

int Game::col_detectHitCallback4(LivePGE *pge1, LivePGE *pge2, int16_t unk1, int16_t unk2) {
	if (pge1 != pge2 && (pge1->flags & 4)) {
		if (pge1->init_PGE->object_type == unk2) {
			if ((pge1->flags & 1) != (pge2->flags & 1)) {
				if (col_detectHitCallbackHelper(pge1, unk1) == 0) {
					pge_sendMessage(pge2->index, pge1->index, unk1);
					return 1;
				}
			}
		}
	}
	return 0;
}

int Game::col_detectHitCallback5(LivePGE *pge1, LivePGE *pge2, int16_t unk1, int16_t unk2) {
	if (pge1 != pge2 && (pge1->flags & 4)) {
		if (pge1->init_PGE->object_type == unk2) {
			if ((pge1->flags & 1) == (pge2->flags & 1)) {
				if (col_detectHitCallbackHelper(pge1, unk1) == 0) {
					pge_sendMessage(pge2->index, pge1->index, unk1);
					return 1;
				}
			}
		}
	}
	return 0;
}

int Game::col_detectHitCallbackHelper(LivePGE *pge, int16_t msgNum) {
	if (_authoring) {
		const int hit = _authoring->acceptsHit(*pge, msgNum);
		if (hit >= 0) return hit;
	}
	InitPGE *init_pge = pge->init_PGE;
	assert(init_pge->obj_node_number < _res._numObjectNodes);
	ObjectNode *on = _res._objectNodesMap[init_pge->obj_node_number];
	if (!on || !on->objects || pge->first_obj_number >= on->num_objects) {
		return 0;
	}
	Object *obj = &on->objects[pge->first_obj_number];
	int i = pge->first_obj_number;
	// A type's rules may run all the way to the end of the object node.
	// Check the bound before dereferencing the next rule, including after ++obj.
	while (i < on->num_objects && pge->obj_type == obj->type) {
		if (obj->opcode2 == 0x6B) { // pge_isToggleable
			if (obj->opcode_arg2 == 0) {
				if (msgNum == 1 || msgNum == 2) return 0xFFFF;
			}
			if (obj->opcode_arg2 == 1) {
				if (msgNum == 3 || msgNum == 4) return 0xFFFF;
			}
		} else if (obj->opcode2 == 0x22) { // pge_hasPiegeSentMessage
			if (obj->opcode_arg2 == msgNum) return 0xFFFF;
		}

		if (obj->opcode1 == 0x6B) { // pge_isToggleable
			if (obj->opcode_arg1 == 0) {
				if (msgNum == 1 || msgNum == 2) return 0xFFFF;
			}
			if (obj->opcode_arg1 == 1) {
				if (msgNum == 3 || msgNum == 4) return 0xFFFF;
			}
		} else if (obj->opcode1 == 0x22) { // pge_hasPiegeSentMessage
			if (obj->opcode_arg1 == msgNum) return 0xFFFF;
		}
		++obj;
		++i;
	}
	return 0;
}

int Game::col_detectGunHitCallback1(LivePGE *pge, int16_t arg2, int16_t arg4, int16_t arg6) {
	int16_t _ax = col_getGridData(pge, 1, arg2);
	if (_ax != 0) {
		if (!(_ax & 2) || (arg6 != 1)) {
			return _ax;
		}
	}
	return 0;
}

int Game::col_detectGunHitCallback2(LivePGE *pge1, LivePGE *pge2, int16_t arg4, int16_t) {
	if (pge1 != pge2 && (pge1->flags & 4)) {
		if (pge1->init_PGE->object_type == 1 || pge1->init_PGE->object_type == 10) {
			uint8_t id;
			if ((pge1->flags & 1) != (pge2->flags & 1)) {
				id = 4;
				if (arg4 == 0) {
					id = 3;
				}
			} else {
				id = 2;
				if (arg4 == 0) {
					id = 1;
				}
			}
			if (col_detectHitCallbackHelper(pge1, id) != 0) {
				pge_sendMessage(pge2->index, pge1->index, id);
				return 1;
			}
		}
	}
	return 0;
}

int Game::col_detectGunHitCallback3(LivePGE *pge1, LivePGE *pge2, int16_t arg4, int16_t) {
	if (pge1 != pge2 && (pge1->flags & 4)) {
		if (pge1->init_PGE->object_type == 1 || pge1->init_PGE->object_type == 12 || pge1->init_PGE->object_type == 10) {
			uint8_t id;
			if ((pge1->flags & 1) != (pge2->flags & 1)) {
				id = 4;
				if (arg4 == 0) {
					id = 3;
				}
			} else {
				id = 2;
				if (arg4 == 0) {
					id = 1;
				}
			}
			if (col_detectHitCallbackHelper(pge1, id) != 0) {
				pge_sendMessage(pge2->index, pge1->index, id);
				return 1;
			}
		}
	}
	return 0;
}

int Game::col_detectGunHit(LivePGE *pge, int16_t arg2, int16_t arg4, col_Callback1 callback1, col_Callback2 callback2, int16_t argA, int16_t argC) {
	int8_t pge_room = pge->room_location;
	if (pge_room < 0 || pge_room >= 0x40) return 0;
	int16_t thr, pos_dx, pos_dy;
	if (argC == -1) {
		thr = pge->init_PGE->data[0];
	} else {
		thr = pge->init_PGE->data[3];
	}
	if (thr > 0) {
		pos_dx = -1;
		pos_dy = -1;
	} else {
		pos_dx = 1;
		pos_dy = 1;
		thr = -thr;
	}
	if (_pge_currentPiegeFacingDir) {
		pos_dx = -pos_dx;
	}
	// Observe the existing gun ray; never run a second collision query or send
	// an extra damage message for cosmetic weapons. Track room wrapping in the
	// firing room's coordinates so the beam cannot pass a native collision.
	const bool conradShot = isConradShotEffect(pge);
	const bool track = effectivePistolStyle() == weapon::Style::Laser && conradShot;
	int muzzleX = 0, muzzleY = 0;
	const bool customRay = _authoring && conradShot && conradFlashOrigin(pge, muzzleX, muzzleY);
	muzzleX /= _vid._layerScale;
	muzzleY /= _vid._layerScale;
	int roomOffset = 0;
	auto endpoint = [&](int cell, bool impact) {
		if (track)
			_weaponFx.trace((roomOffset + cell * 16 + (pos_dx < 0 ? 16 : 0)) * _vid._layerScale, impact);
	};
	int16_t grid_pos_x = (pge->pos_x + 8) >> 4;
	int16_t grid_pos_y = (pge->pos_y - 8) / 72;
	if (grid_pos_x >= -1 && grid_pos_x <= 16 && grid_pos_y >= 0 && grid_pos_y <= 2) {
		grid_pos_y *= 16;
		int var8 = 0;
		int varA = 0;
		if (argA != 0) {
			var8 = pos_dy;
			grid_pos_x += pos_dx;
			varA = 1;
		}
		while (varA <= thr) {
			if (grid_pos_x < 0) {
				pge_room = _res._ctData[CT_LEFT_ROOM + pge_room];
				if (unsigned(pge_room) >= 64) { endpoint(-1, false); return 0; }
				roomOffset -= 256;
				grid_pos_x += 0x10;
			}
			if (grid_pos_x >= 0x10) {
				pge_room = _res._ctData[CT_RIGHT_ROOM + pge_room];
				if (unsigned(pge_room) >= 64) { endpoint(16, false); return 0; }
				roomOffset += 256;
				grid_pos_x -= 0x10;
			}
			int16_t slot = col_findSlot(pge_room * 64 + grid_pos_x + grid_pos_y);
			if (slot >= 0) {
				CollisionSlot *cs = _col_slotsTable[slot];
				while (cs) {
					int r = (this->*callback1)(cs->live_pge, pge, arg2, arg4);
					if (r != 0) { endpoint(grid_pos_x, true); return r; }
					cs = cs->prev_slot;
				}
			}
			if ((this->*callback2)(pge, var8, varA, arg2) != 0) {
				endpoint(grid_pos_x, true);
				return 0;
			}
			if (customRay) {
				int left = grid_pos_x * 16, right = left + 16;
				// Never count a plate behind the muzzle, including the starting cell.
				if (pge_room == pge->room_location) {
					if (pos_dx > 0) left = std::max(left, muzzleX);
					else right = std::min(right, muzzleX + 1);
				}
				const int hit = left < right ? _authoring->gunRayHit(pge_room, left, right, muzzleY, pos_dx) : -1;
				if (hit >= 0) {
					if (track) _weaponFx.trace((roomOffset + hit) * _vid._layerScale, true);
					return 1;
				}
			}
			grid_pos_x += pos_dx;
			++varA;
			var8 += pos_dy;
		}
		endpoint(grid_pos_x, false);
	}
	return 0;
}
