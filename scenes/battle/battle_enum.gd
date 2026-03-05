class_name BattleEnum

enum Opcode{
    ERROR = -1, 
    START = 0, 
    SWITCH = 1, 
    ABILITY = 2, 
    POTION = 3, 
    FLEE = 4, 
    HANDICAP = 5, 
    SLEEP = 6, 
    CONFUSE = 7, 
    READY = 8, 
    END = 9, 
    CAPTURE = 10, 
    CAPTURE_CONTINUE = 11, 
    TERMINATE = 12, 
    MISSED = 13, 
    INVALID = 14, 
    DISCONNECT = 15
}

enum RandomOpcode{
    ERROR = -1, 
    READY = 0, 
    START = 1, 
    BAN = 2, 
    PICK = 3, 
    TERMINATE = 4, 
    UPDATE = 5, 
    SUCCESS = 6, 
    MATCH = 7, 
    PREPARE = 8
}

const INFO_CODES = [-1, 0, 8, 9, 12, 15]
const PENALTY_CODES = [BattleEnum.Opcode.SWITCH, BattleEnum.Opcode.INVALID, BattleEnum.Opcode.SLEEP]
