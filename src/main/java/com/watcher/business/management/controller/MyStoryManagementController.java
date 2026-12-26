package com.watcher.business.management.controller;

import com.watcher.business.board.param.NoticeParam;
import com.watcher.business.board.service.NoticeService;
import com.watcher.business.category.service.CategoryService;
import com.watcher.business.login.service.SignService;
import com.watcher.business.management.param.ManagementParam;
import com.watcher.business.management.param.MemberCategoryParam;
import com.watcher.business.management.service.ManagementService;
import com.watcher.business.member.service.MemberService;
import com.watcher.business.story.param.StoryParam;
import com.watcher.business.story.resp.StoryResp;
import com.watcher.business.story.service.StoryService;
import com.watcher.enums.ResponseCode;
import com.watcher.util.CookieUtil;
import com.watcher.util.JwtTokenUtil;
import org.json.JSONObject;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.LinkedHashMap;
import java.util.List;

@Controller
@RequestMapping(value = "/management")
public class MyStoryManagementController {

    @Autowired
    NoticeService noticeService;

    @Autowired
    CategoryService categoryService;

    @Autowired
    ManagementService managementService;

    @Autowired
    StoryService storyService;

    @Autowired
    MemberService memberService;

    @Autowired
    SignService signService;


    @RequestMapping(value = {"/setting/story/title"}, method = RequestMethod.PUT)
    @ResponseBody
    public LinkedHashMap<String, Object> updateStoryTitle(
            HttpServletRequest request,
            HttpServletResponse response,
            @RequestBody ManagementParam managementParam
    ) throws Exception {
        LinkedHashMap<String, Object> result = new LinkedHashMap<>();

        String sessionId = JwtTokenUtil.getId(CookieUtil.getValue("SESSION_TOKEN"));

        Object loginIdObj = signService.getSessionUser(sessionId).get("LOGIN_ID");
        if (loginIdObj == null) {
            throw new Exception("2105");
        }

        String storyTitle = managementParam.getStoryTitle() == null
                ? ""
                : managementParam.getStoryTitle().trim();

        if (storyTitle.isEmpty() || storyTitle.length() > 15) {
            throw new Exception("2303");
        }

        String loginId = String.valueOf(loginIdObj);
        managementParam.setStoryTitle(storyTitle);
        managementParam.setLoginId(loginId);
        managementParam.setUptId(loginId);

        managementService.updateStoryTitle(managementParam);


        result.put("storyTitle", storyTitle);
        result.put("code", ResponseCode.SUCCESS_0000.getCode());
        result.put("message", ResponseCode.SUCCESS_0000.getMessage());

        return result;
    }


    @RequestMapping(value = {"/{pageName}"}, method = RequestMethod.GET)
    public ModelAndView movePage(
            HttpServletRequest request,
            @PathVariable("pageName") String pageName
    ) throws Exception {

        if (!"pcOnly".equals(pageName)) {
            String userAgent = request.getHeader("User-Agent");
            if (userAgent != null && userAgent.matches(".*(iPhone|iPod|Android|Windows CE|BlackBerry|Symbian|Windows Phone|webOS|Opera Mini|Opera Mobi|POLARIS|IEMobile|lgtelecom|nokia).*")) {
                // 모바일 접속인 경우 안내 페이지로 리다이렉트 (무한 루프 방지됨)
                return new ModelAndView("redirect:/management/pcOnly");
            }
        }

        ModelAndView mv = new ModelAndView("management/" + pageName);
        return mv;
    }


    @RequestMapping(value = {"/board/external"}, method = RequestMethod.GET)
    public ModelAndView movePage() throws Exception {
        ModelAndView mv = new ModelAndView("management/boardExternal");
        return mv;
    }


    @RequestMapping(value = {"/board/external/storys"}, method = RequestMethod.GET)
    @ResponseBody
    public LinkedHashMap<String, Object> getStorysExternal(StoryParam storyParam) throws Exception {
        LinkedHashMap<String, Object> result = new LinkedHashMap<>();

        String sessionId = JwtTokenUtil.getId(CookieUtil.getValue("SESSION_TOKEN"));
        String memId = String.valueOf(signService.getSessionUser(sessionId).get("ID"));

        storyParam.setSearchMemId(memId);
        List<StoryResp> storys = storyService.getListExternal(storyParam);

        result.put("dto", storyParam);
        result.put("list", storys);
        result.put("code", ResponseCode.SUCCESS_0000.getCode());
        result.put("message", ResponseCode.SUCCESS_0000.getMessage());

        return result;
    }


    @RequestMapping(value = {"/board/external/storys"}, method = RequestMethod.DELETE)
    @ResponseBody
    public LinkedHashMap<String, Object> deleteStorysExternal(StoryParam storyParam)
            throws Exception {
        LinkedHashMap<String, Object> result = new LinkedHashMap<>();

        if (!JwtTokenUtil.verifyToken(CookieUtil.getValue("SESSION_TOKEN"))) {
            throw new Exception("2102");
        }

        String sessionId = JwtTokenUtil.getId(CookieUtil.getValue("SESSION_TOKEN"));
        String memId = String.valueOf(signService.getSessionUser(sessionId).get("ID"));

        try {
            storyParam.setRegId(memId);
            storyService.deleteStoryExternal(storyParam);
        } catch (Exception e) {
            throw new Exception("2000");
        }

        result.put("code", ResponseCode.SUCCESS_0000.getCode());
        result.put("message", ResponseCode.SUCCESS_0000.getMessage());

        return result;
    }


    @RequestMapping(value = {"/board/popularity/storys"}, method = RequestMethod.GET)
    @ResponseBody
    public LinkedHashMap<String, Object> getPopularityStorys(
            HttpServletRequest request,
            HttpServletResponse response,
            StoryParam storyParam
    ) throws Exception {
        LinkedHashMap<String, Object> result = new LinkedHashMap<>();

        String token = request.getHeader("Authorization").replace("Bearer ", "");
        String sessionId = signService.getSessionId(signService.validation(token));

        storyParam.setSearchMemId(String.valueOf(signService.getSessionUser(sessionId).get("ID")));

        result.put("list", storyService.getListManagemenPopular(storyParam));
        result.put("code", ResponseCode.SUCCESS_0000.getCode());
        result.put("message", ResponseCode.SUCCESS_0000.getMessage());

        return result;
    }

    @RequestMapping(value = {"/board/storys"}, method = RequestMethod.GET)
    @ResponseBody
    public LinkedHashMap<String, Object> getStorys(
            HttpServletRequest request,
            HttpServletResponse response,
            StoryParam storyParam
    ) throws Exception {
        LinkedHashMap<String, Object> result = new LinkedHashMap<>();

        String token = request.getHeader("Authorization").replace("Bearer ", "");
        String sessionId = signService.getSessionId(signService.validation(token));

        storyParam.setSearchMemId(String.valueOf(signService.getSessionUser(sessionId).get("ID")));

        result.put("list", storyService.getListManagement(storyParam));
        result.put("dto", storyParam);
        result.put("code", ResponseCode.SUCCESS_0000.getCode());
        result.put("message", ResponseCode.SUCCESS_0000.getMessage());

        return result;
    }

    @RequestMapping(value = {"/board/storys"}, method = RequestMethod.DELETE)
    @ResponseBody
    public LinkedHashMap<String, Object> deleteStorys(
            HttpServletRequest request,
            HttpServletResponse response,
            StoryParam storyParam
    ) throws Exception {
        LinkedHashMap<String, Object> result = new LinkedHashMap<>();

        String token = request.getHeader("Authorization").replace("Bearer ", "");
        String sessionId = signService.getSessionId(signService.validation(token));

        Object loginId = signService.getSessionUser(sessionId).get("LOGIN_ID");
        storyParam.setRegId(String.valueOf(loginId));
        storyParam.setUptId(String.valueOf(loginId));

        storyService.deleteStorys(storyParam);

        result.put("code", ResponseCode.SUCCESS_0000.getCode());
        result.put("message", ResponseCode.SUCCESS_0000.getMessage());

        return result;
    }

    @RequestMapping(value = {"/board/storys/private"}, method = RequestMethod.PUT)
    @ResponseBody
    public LinkedHashMap<String, Object> updateStorysPrivate(
            HttpServletRequest request,
            HttpServletResponse response,
            @RequestBody StoryParam storyParam
    ) throws Exception {
        LinkedHashMap<String, Object> result = new LinkedHashMap<>();

        String token = request.getHeader("Authorization").replace("Bearer ", "");
        String sessionId = signService.getSessionId(signService.validation(token));

        Object loginId = signService.getSessionUser(sessionId).get("LOGIN_ID");
        storyParam.setRegId(String.valueOf(loginId));
        storyParam.setUptId(String.valueOf(loginId));
        storyService.updateStorysPrivate(storyParam);

        result.put("code", ResponseCode.SUCCESS_0000.getCode());
        result.put("message", ResponseCode.SUCCESS_0000.getMessage());

        return result;
    }

    @RequestMapping(value = {"/board/storys/public"}, method = RequestMethod.PUT)
    @ResponseBody
    public LinkedHashMap<String, Object> updateStorysPublic(
            HttpServletRequest request,
            HttpServletResponse response,
            @RequestBody StoryParam storyParam
    ) throws Exception {
        LinkedHashMap<String, Object> result = new LinkedHashMap<>();

        String token = request.getHeader("Authorization").replace("Bearer ", "");
        String sessionId = signService.getSessionId(signService.validation(token));

        Object loginId = signService.getSessionUser(sessionId).get("LOGIN_ID");
        storyParam.setRegId(String.valueOf(loginId));
        storyParam.setUptId(String.valueOf(loginId));
        storyService.updateStorysPublic(storyParam);

        result.put("code", ResponseCode.SUCCESS_0000.getCode());
        result.put("message", ResponseCode.SUCCESS_0000.getMessage());

        return result;
    }

    @RequestMapping(value = {"/board/notices"}, method = RequestMethod.GET)
    @ResponseBody
    public LinkedHashMap<String, Object> getNotices(
            HttpServletRequest request,
            HttpServletResponse response,
            NoticeParam noticeParam
    ) throws Exception {
        LinkedHashMap<String, Object> result = new LinkedHashMap<>();

        String token = request.getHeader("Authorization").replace("Bearer ", "");
        String sessionId = signService.getSessionId(signService.validation(token));

        noticeParam.setSearchMemId(String.valueOf(signService.getSessionUser(sessionId).get("ID")));

        if (noticeParam.getSearchSecretYn() == null || noticeParam.getSearchSecretYn().isEmpty()) {
            noticeParam.setSearchSecretYn("ALL");
        }

        result.put("list", noticeService.getListNotice(noticeParam));
        result.put("dto", noticeParam);
        result.put("code", ResponseCode.SUCCESS_0000.getCode());
        result.put("message", ResponseCode.SUCCESS_0000.getMessage());

        return result;
    }

    @RequestMapping(value = {"/board/notices"}, method = RequestMethod.DELETE)
    @ResponseBody
    public LinkedHashMap<String, Object> deleteNotices(
            HttpServletRequest request,
            HttpServletResponse response,
            NoticeParam noticeParam
    ) throws Exception {
        LinkedHashMap<String, Object> result = new LinkedHashMap<>();

        String token = request.getHeader("Authorization").replace("Bearer ", "");
        String sessionId = signService.getSessionId(signService.validation(token));

        Object loginId = signService.getSessionUser(sessionId).get("LOGIN_ID");
        noticeParam.setRegId(String.valueOf(loginId));
        noticeParam.setUptId(String.valueOf(loginId));

        noticeService.deletes(noticeParam);

        result.put("code", ResponseCode.SUCCESS_0000.getCode());
        result.put("message", ResponseCode.SUCCESS_0000.getMessage());

        return result;
    }

    @RequestMapping(value = {"/board/notices/public"}, method = RequestMethod.PUT)
    @ResponseBody
    public LinkedHashMap<String, Object> updateNoticesPublic(
            HttpServletRequest request,
            HttpServletResponse response,
            @RequestBody NoticeParam noticeParam
    ) throws Exception {
        LinkedHashMap<String, Object> result = new LinkedHashMap<>();

        String token = request.getHeader("Authorization").replace("Bearer ", "");
        String sessionId = signService.getSessionId(signService.validation(token));

        Object loginId = signService.getSessionUser(sessionId).get("LOGIN_ID");
        noticeParam.setRegId(String.valueOf(loginId));
        noticeParam.setUptId(String.valueOf(loginId));
        noticeService.updateNoticesPublic(noticeParam);

        result.put("code", ResponseCode.SUCCESS_0000.getCode());
        result.put("message", ResponseCode.SUCCESS_0000.getMessage());

        return result;
    }

    @RequestMapping(value = {"/board/notices/private"}, method = RequestMethod.PUT)
    @ResponseBody
    public LinkedHashMap<String, Object> updateNoticesPrivate(
            HttpServletRequest request,
            HttpServletResponse response,
            @RequestBody NoticeParam noticeParam
    ) throws Exception {
        LinkedHashMap<String, Object> result = new LinkedHashMap<>();

        String token = request.getHeader("Authorization").replace("Bearer ", "");
        String sessionId = signService.getSessionId(signService.validation(token));

        Object loginId = signService.getSessionUser(sessionId).get("LOGIN_ID");
        noticeParam.setRegId(String.valueOf(loginId));
        noticeParam.setUptId(String.valueOf(loginId));
        noticeService.updateNoticesPrivate(noticeParam);

        result.put("code", ResponseCode.SUCCESS_0000.getCode());
        result.put("message", ResponseCode.SUCCESS_0000.getMessage());

        return result;
    }


    @RequestMapping(value = {"/category"}, method = RequestMethod.POST)
    @ResponseBody
    public LinkedHashMap<String, Object> insertCategory(
            HttpServletRequest request,
            HttpServletResponse response,
            @RequestBody MemberCategoryParam memberCategoryParam
    ) throws Exception {
        LinkedHashMap<String, Object> result = new LinkedHashMap<>();

        String token = request.getHeader("Authorization").replace("Bearer ", "");
        String sessionId = signService.getSessionId(signService.validation(token));

        Object loginId = signService.getSessionUser(sessionId).get("LOGIN_ID");
        memberCategoryParam.setRegId(String.valueOf(loginId));
        memberCategoryParam.setUptId(String.valueOf(loginId));
        memberCategoryParam.setLoginId(String.valueOf(loginId));

        String id = categoryService.insertOrUpdate(memberCategoryParam);

        result.put("insertIds", id);
        result.put("code", ResponseCode.SUCCESS_0000.getCode());
        result.put("message", ResponseCode.SUCCESS_0000.getMessage());

        return result;
    }

    @RequestMapping(value = {"/setting/story"}, method = RequestMethod.GET)
    @ResponseBody
    public LinkedHashMap<String, Object> getMyStorySettingInfo(
            HttpServletRequest request,
            HttpServletResponse response,
            ManagementParam managementParam
    ) throws Exception {
        LinkedHashMap<String, Object> result = new LinkedHashMap<>();

        String token = request.getHeader("Authorization").replace("Bearer ", "");
        String sessionId = signService.getSessionId(signService.validation(token));

        managementParam.setLoginId(signService.getSessionUser(sessionId).get("LOGIN_ID"));
        JSONObject managementDatas = new JSONObject(
                managementService.getStorySettingInfo(managementParam));

        result.put("info", managementDatas.toString());
        result.put("code", ResponseCode.SUCCESS_0000.getCode());
        result.put("message", ResponseCode.SUCCESS_0000.getMessage());

        return result;
    }

    @RequestMapping(value = {"/setting/story"}, method = RequestMethod.PUT)
    @ResponseBody
    public LinkedHashMap<String, Object> updateMyStorySettingInfo(
            HttpServletRequest request,
            HttpServletResponse response,
            @RequestBody ManagementParam managementParam
    ) throws Exception {
        LinkedHashMap<String, Object> result = new LinkedHashMap<>();

        String token = request.getHeader("Authorization").replace("Bearer ", "");
        String sessionId = signService.getSessionId(signService.validation(token));

        Object loginId = signService.getSessionUser(sessionId).get("LOGIN_ID");
        managementParam.setRegId(String.valueOf(loginId));
        managementParam.setUptId(String.valueOf(loginId));
        managementParam.setLoginId(String.valueOf(loginId));

        managementService.updateStorySettingInfo(managementParam);

        result.put("code", ResponseCode.SUCCESS_0000.getCode());
        result.put("message", ResponseCode.SUCCESS_0000.getMessage());

        return result;
    }
}
