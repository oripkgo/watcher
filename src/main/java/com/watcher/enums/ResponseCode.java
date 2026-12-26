package com.watcher.enums;

import java.util.LinkedHashMap;
import java.util.Map;

public enum ResponseCode {
    SUCCESS_0000(200, "0000", "OK"),

    /**
     * 1xxx~5xxx : 클라이언트 오류, 6xxx~9xxx : 서버오류
     */


    // 2xxx: 클라이언트 요청 값 오류
    ERROR_2000(400, "2000", "잘못된 클라이언트 요청"),
    ERROR_2001(400, "2001", "API 필수값 미존재"),

    // 21xx : 토큰관련 오류
    ERROR_2101(400, "2101", "API TOKEN 검증 오류"),
    ERROR_2102(400, "2102", "TOKEN 무결성 검증 실패"),
    ERROR_2103(400, "2103", "TOKEN과 매칭되는 세션조회 실패"),
    ERROR_2104(400, "2104", "TOKEN 미존재"),
    ERROR_2105(400, "2105", "사용자 정보를 찾을 수 없습니다."),

    // 22xx : 댓글관련 오류
    ERROR_2201(400, "2201", "댓글 내용 미입력"),
    ERROR_2202(400, "2202", "댓글 입력권한이 없습니다."),


    // 23xx : 스토리 및 공지 등록/수정 암호화 키 관련 오류
    ERROR_2301(400, "2301", "스토리 등록/수정 권한이 유효하지 않습니다."),
    ERROR_2302(400, "2302", "공지 등록/수정 권한이 유효하지 않습니다."),
    ERROR_2303(400, "2303", "블로그명은 1자 이상 15자 이하로 입력해 주세요."),

    // 3xxx: 세션오류
    ERROR_3001(400, "3001", "세션유지시간을 초과했습니다."),

    // 4xxx: 업로드오류
    ERROR_4001(400, "4001", "파일저장에 실패했습니다."),

    // 7xxx: 통신관련 오류

    // 8xxx: 암호화, 토큰 관련 오류

    // 9xxx: 서버 기본 오류
    ERROR_9999(500, "9999", "정의되지 않은 서버 오류"),
    ;

    private int status;
    private String code;
    private String message;

    ResponseCode(int status, String code, String msg) {
        this.status = status;
        this.code = code;
        this.message = msg;
    }

    public int getStatus() {
        return status;
    }

    public void setStatus(int status) {
        this.status = status;
    }

    public String getCode() {
        return code;
    }

    public void setCode(String code) {
        this.code = code;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public Map<String, String> getMap() {
        Map<String, String> result = new LinkedHashMap<>();
        result.put("code", this.getCode());
        result.put("message", this.getMessage());
        return result;
    }

}
